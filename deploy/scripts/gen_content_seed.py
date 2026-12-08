#!/usr/bin/env python3
"""生成内容补齐 SQL：景点简介扩写 + 主题路线扩充。

两个数据问题都源自最初的种子数据太薄：100 个景点简介平均只有 10 个字（详情页大片空白），
路线只有 29 条（每城 1-2 条）。本脚本把它们补到可演示的密度。

用法：
    python3 deploy/scripts/gen_content_seed.py <dump.tsv> <out_dir>

dump.tsv 的格式与 gen_route_schedule_seed.py 相同：
    先若干行 route（id, title, city_id, duration_days, difficulty），一行 --SEP--，
    再若干行 attraction（id, city_id, name, rating, ticket_price, latitude, longitude）。

输出：
    out_dir/update_attraction_descriptions.sql  按景点名 UPDATE，幂等
    out_dir/seed_routes_extra.sql               30 条主题路线 + 对应行程，幂等
"""
from __future__ import annotations

import collections
import json
import os
import sys

from gen_route_schedule_seed import geo_cluster, load  # 复用地理聚类与解析


def sql_escape(value: str) -> str:
    return value.replace("\\", "\\\\").replace("'", "''")


def build_description_sql(descriptions: dict, names_by_city: dict) -> str:
    lines = [
        "-- 景点简介扩写：原始种子数据平均 10 字，详情页大面积空白",
        "-- 由 deploy/scripts/gen_content_seed.py 生成，按景点名 UPDATE，可重复执行",
        "SET NAMES utf8mb4;",
        "",
    ]
    unmatched = []
    known = {name for names in names_by_city.values() for name in names}
    for name, text in descriptions.items():
        if name not in known:
            unmatched.append(name)
            continue
        lines.append(
            f"UPDATE attraction SET description = '{sql_escape(text)}' WHERE name = '{sql_escape(name)}';"
        )
    lines.append("")
    if unmatched:
        lines.append("-- 未在数据库中找到的景点名（已跳过）：" + "、".join(unmatched))
    return "\n".join(lines) + "\n"


def build_route_sql(routes: list, attractions_by_city: dict) -> str:
    lines = [
        "-- 主题路线扩充：每城新增 2 条，路线总数 29 → 59",
        "-- 由 deploy/scripts/gen_content_seed.py 生成，按 (city_id, title) 判重，可重复执行",
        "SET NAMES utf8mb4;",
        "",
    ]
    for city_id, title, days, difficulty, description in routes:
        lines.append(
            "INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, "
            "user_id, view_count, like_count, is_public, status, version, created_at, updated_at)"
        )
        lines.append(
            f"SELECT '{sql_escape(title)}', '{sql_escape(description)}', {city_id}, {days}, "
            f"'{sql_escape(difficulty)}', NULL, {(city_id % 15) + 1}, "
            f"{800 + city_id * 137 % 4200}, {60 + city_id * 29 % 400}, 1, 'PUBLISHED', 0, NOW(), NOW()"
            " FROM DUAL"
        )
        lines.append(f"WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '{sql_escape(title)}' AND city_id = {city_id});")
        lines.append("")

    titles = ", ".join(f"'{sql_escape(item[1])}'" for item in routes)
    lines.append("-- 重算这些路线的行程：先清理再插入，避免重复运行叠加")
    lines.append(f"DELETE ra FROM route_attractions ra JOIN route r ON r.id = ra.route_id WHERE r.title IN ({titles});")
    lines.append("")

    for city_id, title, days, _difficulty, _description in routes:
        pool = sorted(attractions_by_city.get(city_id, []), key=lambda item: -item["rating"])
        if not pool:
            continue
        target = min(max(2, days * 2), len(pool))
        groups = geo_cluster(pool[:target], days)
        for day_index, group in enumerate(groups, start=1):
            for order, attraction in enumerate(group, start=1):
                lines.append(
                    "INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)"
                )
                lines.append(
                    f"SELECT r.id, {attraction['id']}, {day_index}, {order}, NULL, NOW() FROM route r "
                    f"WHERE r.title = '{sql_escape(title)}' AND r.city_id = {city_id};"
                )
        lines.append("")
    return "\n".join(lines) + "\n"


def main() -> int:
    if len(sys.argv) != 3:
        print(__doc__, file=sys.stderr)
        return 1
    dump_path, out_dir = sys.argv[1], sys.argv[2]
    base = os.path.dirname(os.path.abspath(__file__))
    data_dir = os.path.join(os.path.dirname(base), "data")

    descriptions = json.load(open(os.path.join(data_dir, "attraction_descriptions.json"), encoding="utf-8"))
    routes = json.load(open(os.path.join(data_dir, "routes_extra.json"), encoding="utf-8"))

    _route_rows, attraction_rows = load(dump_path)
    attractions_by_city = collections.defaultdict(list)
    names_by_city = collections.defaultdict(list)
    for row in attraction_rows:
        if len(row) < 7:
            continue
        attractions_by_city[int(row[1])].append({
            "id": int(row[0]),
            "name": row[2],
            "rating": float(row[3] or 0),
            "lat": float(row[5] or 0),
            "lng": float(row[6] or 0),
        })
        names_by_city[int(row[1])].append(row[2])

    os.makedirs(out_dir, exist_ok=True)
    desc_sql = build_description_sql(descriptions, names_by_city)
    route_sql = build_route_sql(routes, attractions_by_city)
    open(os.path.join(out_dir, "update_attraction_descriptions.sql"), "w", encoding="utf-8", newline="\n").write(desc_sql)
    open(os.path.join(out_dir, "seed_routes_extra.sql"), "w", encoding="utf-8", newline="\n").write(route_sql)
    print(f"描述 SQL: {len(desc_sql.splitlines())} 行；路线 SQL: {len(route_sql.splitlines())} 行")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
