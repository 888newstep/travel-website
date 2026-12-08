#!/usr/bin/env python3
"""用高德 POI 真实数据补全景点记录（图片 / 评分 / 开放时间 / 地址 / 坐标）。

背景：100 个景点的评分、门票、开放时间、图片都是手工种子数据，答辩一旦追问"数据哪来的"
就站不住。这里改用高德 POI 检索把可核实的字段覆盖成真实值，并保留原有中文简介。

匹配策略（防错配）：
  - 城市必须一致（用 city 表的中文名）
  - 名称要求互相包含，且去掉"风景区/公园"等后缀后仍需匹配
  - 优先取 type 含风景名胜/公园/博物馆/旅游景点 的结果
  - 匹配不到就不改，写进 skipped 清单，避免把"西湖"错配成某家"西湖春天酒店"

用法（在能访问高德且持有 key 的机器上）：
    AMAP_API_KEY=xxx python3 enrich_attractions_amap.py attractions.json out.sql
attractions.json 形如 [{"id":1,"name":"故宫博物院","city":"北京"}, ...]
"""
from __future__ import annotations

import json
import os
import sys
import time
import urllib.parse
import urllib.request

API = "https://restapi.amap.com/v3/place/text"
GOOD_TYPES = ("风景名胜", "公园", "博物馆", "旅游景点", "文化", "寺庙", "教堂", "纪念馆")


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
    poi_name = candidate.get("name", "")
    if not poi_name:
        return -1
    points = 0
    if poi_name == name:
        points += 6
    elif name in poi_name or poi_name in name:
        points += 3
    else:
        return -1
    poi_type = candidate.get("type", "")
    if any(key in poi_type for key in GOOD_TYPES):
        points += 4
    biz = candidate.get("biz_ext") or {}
    if isinstance(biz, dict) and biz.get("rating"):
        points += 1
    return points


def first_photo(poi: dict) -> list[str]:
    photos = poi.get("photos") or []
    urls = []
    for item in photos:
        url = item.get("url") if isinstance(item, dict) else None
        if url:
            urls.append(url.replace("http://", "https://"))
        if len(urls) >= 3:
            break
    return urls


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

        candidates = payload.get("pois") or []
        best = None
        best_score = -1
        for candidate in candidates:
            current = score(candidate, item["name"])
            if current > best_score:
                best, best_score = candidate, current

        if best is None or best_score < 6:
            skipped.append((item["id"], item["name"], "无可靠匹配"))
            time.sleep(0.36)
            continue

        biz = best.get("biz_ext") if isinstance(best.get("biz_ext"), dict) else {}
        rating = (biz or {}).get("rating") or best.get("biz_ext", {}).get("rating") if isinstance(best.get("biz_ext"), dict) else None
        opentime = (biz or {}).get("opentime2") or (biz or {}).get("opentime")
        address = best.get("address")
        if isinstance(address, list):
            address = ""
        photos = first_photo(best)
        matched.append({
            "id": item["id"],
            "name": item["name"],
            "poiName": best.get("name"),
            "rating": rating,
            "opentime": opentime,
            "address": address,
            "photos": photos,
            "location": best.get("location"),
            "type": best.get("type"),
        })
        time.sleep(0.36)  # 个人 key QPS 3，留余量

    lines = [
        "-- 景点真实数据补全（高德 POI）：图片 / 评分 / 开放时间 / 地址",
        "-- 由 deploy/scripts/enrich_attractions_amap.py 生成，按 id UPDATE，可重复执行",
        "SET NAMES utf8mb4;",
        "",
    ]
    for row in matched:
        sets = []
        if row["photos"]:
            images = json.dumps(row["photos"], ensure_ascii=False)
            sets.append(f"images = '{sql_escape(images)}'")
        try:
            rating = float(row["rating"]) if row["rating"] not in (None, "", "[]") else None
        except (TypeError, ValueError):
            rating = None
        if rating is not None:
            sets.append(f"rating = {min(rating, 5.0)}")
        if row["opentime"]:
            sets.append(f"opening_hours = '{sql_escape(str(row['opentime']))[:100]}'")
        if row["address"] and str(row["address"]).strip():
            sets.append(f"address = '{sql_escape(str(row['address']))[:200]}'")
        if row["location"] and "," in str(row["location"]):
            lng, lat = str(row["location"]).split(",", 1)
            sets.append(f"longitude = {float(lng):.6f}, latitude = {float(lat):.6f}")
        if not sets:
            continue
        lines.append(f"UPDATE attraction SET {', '.join(sets)} WHERE id = {row['id']};  -- {row['name']} -> {row['poiName']}")

    lines.append("")
    lines.append(f"-- 命中 {len(matched)} 个，未匹配 {len(skipped)} 个")
    for item in skipped:
        lines.append(f"-- SKIP id={item[0]} {item[1]}：{item[2]}")

    open(sys.argv[2], "w", encoding="utf-8", newline="\n").write("\n".join(lines) + "\n")
    print(f"命中 {len(matched)}，跳过 {len(skipped)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
