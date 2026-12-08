#!/usr/bin/env python3
"""为指定餐厅重新检索高德 POI，取第 N 张照片，用于消解同一门店图重复的场景。

用法：
    AMAP_API_KEY=xxx python3 refetch_photo.py <index> <out.sql> "城市|餐厅名" ["城市|餐厅名"...]
"""
from __future__ import annotations

import json
import os
import sys
import time
import urllib.parse
import urllib.request

API = "https://restapi.amap.com/v3/place/text"
DINING_TYPES = ("餐饮服务", "中餐厅", "外国餐厅", "快餐厅", "休闲餐饮", "咖啡厅", "茶艺馆", "冷饮店", "糕饼店")


def main() -> int:
    if len(sys.argv) < 4:
        print(__doc__, file=sys.stderr)
        return 1
    photo_index = int(sys.argv[1])
    out_path = sys.argv[2]
    targets = sys.argv[3:]
    key = os.environ.get("AMAP_API_KEY", "").strip()
    if not key:
        print("缺少 AMAP_API_KEY", file=sys.stderr)
        return 2

    lines = ["-- 备选照片补丁：同图重复时取同 POI 的第 %d 张" % (photo_index + 1), "SET NAMES utf8mb4;", ""]
    for target in targets:
        city, name = target.split("|", 1)
        params = {
            "keywords": name, "city": city, "citylimit": "true",
            "offset": "10", "page": "1", "extensions": "all", "key": key,
        }
        try:
            with urllib.request.urlopen(f"{API}?{urllib.parse.urlencode(params)}", timeout=20) as response:
                payload = json.loads(response.read().decode("utf-8"))
        except Exception as exception:
            print(f"FAIL {name}: {exception}", file=sys.stderr)
            continue

        for poi in payload.get("pois") or []:
            poi_name = poi.get("name", "") or ""
            left = name.split("(")[0].split("（")[0]
            right = poi_name.split("(")[0].split("（")[0]
            if not (left and right and (left in right or right in left)):
                continue
            if not any(k in (poi.get("type") or "") for k in DINING_TYPES):
                continue
            photos = poi.get("photos") or []
            urls = [p.get("url", "").replace("http://", "https://") for p in photos if isinstance(p, dict)]
            urls = [u for u in urls if u]
            if len(urls) <= photo_index:
                print(f"SKIP {name}: 照片不足（{len(urls)} 张）", file=sys.stderr)
                break
            chosen = urls[photo_index]
            lines.append(f"UPDATE restaurant SET image_url = '{chosen}' WHERE name LIKE '%{name.split('(')[0]}%' AND image_url = '{urls[0]}';  -- {name}")
            print(f"OK {name} -> photo#{photo_index + 1}")
            break
        time.sleep(0.4)

    open(out_path, "w", encoding="utf-8", newline="\n").write("\n".join(lines) + "\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
