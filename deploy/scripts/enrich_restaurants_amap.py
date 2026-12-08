#!/usr/bin/env python3
"""用高德 POI 真实门店照片补全餐厅 image_url。

背景：93 家餐厅此前共用 8 张「菜系示意图」，同一城市页面上会出现 3-5 家店同一张图。
这里改成按门店检索高德 POI，取真实店面/菜品照片；匹配不到的不动，留给本地菜系图兜底。

匹配策略（防错配）：
  - 城市限定（citylimit=true）
  - 名称完全相等 > 名称互含 > 去掉括号分店名后的主名互含
  - 高德 type 必须落在「餐饮服务」大类，否则直接判负
  - 打分 < 6 视为不可靠，不采用（宁可用示意图也不放错门店）

用法（在能访问高德且持有 key 的机器上执行）：
    AMAP_API_KEY=xxx python3 enrich_restaurants_amap.py restaurants.json out.sql
restaurants.json 形如 [{"id":1,"name":"全聚德烤鸭店(前门店)","city":"北京","cuisine_type":"北京菜"}, ...]
"""
from __future__ import annotations

import json
import os
import re
import sys
import time
import urllib.parse
import urllib.request

API = "https://restapi.amap.com/v3/place/text"
DINING_TYPES = ("餐饮服务", "中餐厅", "外国餐厅", "快餐厅", "休闲餐饮", "咖啡厅", "茶艺馆", "冷饮店", "糕饼店")

BRACKET_RE = re.compile(r"[（(].*?[)）]")


def base_name(name: str) -> str:
    """去掉括号分店后缀，得到门店主名，用于宽松匹配。"""
    stripped = BRACKET_RE.sub("", name).strip()
    return stripped or name


def request_pois(key: str, name: str, city: str):
    params = {
        "keywords": name,
        "city": city,
        "citylimit": "true",
        "offset": "10",
        "page": "1",
        "extensions": "all",
        "key": key,
    }
    url = f"{API}?{urllib.parse.urlencode(params)}"
    with urllib.request.urlopen(url, timeout=20) as response:
        return json.loads(response.read().decode("utf-8"))


def score(candidate: dict, name: str) -> int:
    poi_name = candidate.get("name", "") or ""
    if not poi_name:
        return -1
    poi_type = candidate.get("type", "") or ""
    if not any(key in poi_type for key in DINING_TYPES):
        return -1  # 不是餐饮 POI，直接排除（避免把同名写字楼/景点当餐厅）

    points = 0
    if poi_name == name:
        points += 6
    elif name in poi_name or poi_name in name:
        points += 5
    else:
        left, right = base_name(name), base_name(poi_name)
        if left and right and (left in right or right in left):
            points += 3
        else:
            return -1

    if "餐饮服务" in poi_type:
        points += 3
    biz = candidate.get("biz_ext") if isinstance(candidate.get("biz_ext"), dict) else {}
    if biz.get("rating") not in (None, "", "[]"):
        points += 1
    if candidate.get("photos"):
        points += 1
    return points


def first_photo(poi: dict) -> str | None:
    photos = poi.get("photos") or []
    for item in photos:
        url = item.get("url") if isinstance(item, dict) else None
        if url:
            url = url.replace("http://", "https://")
            return url if len(url) <= 200 else None
    return None


def sql_escape(value: str) -> str:
    return value.replace("\\", "\\\\").replace("'", "''")


def main() -> int:
    if len(sys.argv) != 3:
        print(__doc__, file=sys.stderr)
        return 1
    key = os.environ.get("AMAP_API_KEY", "").strip()
    if not key:
        print("缺少 AMAP_API_KEY 环境变量", file=sys.stderr)
        return 2

    targets = json.load(open(sys.argv[1], encoding="utf-8"))
    matched, skipped = [], []

    for item in targets:
        try:
            payload = request_pois(key, item["name"], item["city"])
        except Exception as exception:  # 网络异常不中断整批
            skipped.append((item["id"], item["name"], f"请求失败:{exception}"))
            time.sleep(0.5)
            continue

        best, best_score = None, -1
        for candidate in payload.get("pois") or []:
            current = score(candidate, item["name"])
            if current > best_score:
                best, best_score = candidate, current

        photo = first_photo(best) if best else None
        if best is None or best_score < 6 or not photo:
            reason = "无可靠匹配" if best is None or best_score < 6 else "匹配到但无照片"
            skipped.append((item["id"], item["name"], reason))
            time.sleep(0.36)
            continue

        biz = best.get("biz_ext") if isinstance(best.get("biz_ext"), dict) else {}
        matched.append({
            "id": item["id"],
            "name": item["name"],
            "poiName": best.get("name"),
            "score": best_score,
            "photo": photo,
            "rating": biz.get("rating"),
            "address": best.get("address") if isinstance(best.get("address"), str) else None,
        })
        time.sleep(0.36)  # 个人 key QPS 3，留余量

    lines = [
        "-- 餐厅真实门店照片补全（高德 POI）",
        "-- 由 deploy/scripts/enrich_restaurants_amap.py 生成，按 id UPDATE，可重复执行",
        "SET NAMES utf8mb4;",
        "",
    ]
    for row in matched:
        sets = [f"image_url = '{sql_escape(row['photo'])}'"]
        try:
            rating = float(row["rating"]) if row["rating"] not in (None, "", "[]") else None
        except (TypeError, ValueError):
            rating = None
        if rating is not None:
            sets.append(f"rating = {min(rating, 5.0):.2f}")
        if row["address"] and row["address"].strip():
            sets.append(f"address = '{sql_escape(row['address'].strip())[:200]}'")
        lines.append(
            f"UPDATE restaurant SET {', '.join(sets)} WHERE id = {row['id']};"
            f"  -- {row['name']} -> {row['poiName']} (score {row['score']})"
        )

    lines.append("")
    lines.append(f"-- 命中 {len(matched)} 个，未匹配 {len(skipped)} 个")
    for item in skipped:
        lines.append(f"-- SKIP id={item[0]} {item[1]}：{item[2]}")

    open(sys.argv[2], "w", encoding="utf-8", newline="\n").write("\n".join(lines) + "\n")
    print(f"命中 {len(matched)}，跳过 {len(skipped)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
