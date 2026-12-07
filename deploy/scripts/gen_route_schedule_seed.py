#!/usr/bin/env python3
"""生成种子路线的行程安排 SQL（route_attractions）。

为什么需要这个脚本：演示库里 29 条路线此前只有 23 条零散关联，路线详情页排不出
有意义的行程。这里按「天数 × 2 个景点」从所属城市按评分优先取景点，再用带容量约束的
k-means 做地理聚类，把地理上相邻的景点放进同一天，天内用最近邻排序，避免出现
"上午故宫、下午七十公里外的长城、傍晚回市区天坛"这种一天跑穿城市的行程。

用法：
    # 1) 在服务器上把数据导出成 TSV（制表符分隔，两段用 --SEP-- 分隔）
    docker exec mysql-8 mysql -uroot -p*** --default-character-set=utf8mb4 -N -B -e "
      USE travel_website;
      SELECT id, title, city_id, duration_days, difficulty FROM route ORDER BY id;
      SELECT '--SEP--';
      SELECT id, city_id, name, rating, ticket_price, latitude, longitude FROM attraction ORDER BY city_id, id;
    " > /tmp/route_dump.tsv

    # 2) 生成 SQL
    python3 deploy/scripts/gen_route_schedule_seed.py /tmp/route_dump.tsv > deploy/sql/seed_route_schedules.sql

生成的 SQL 先按 route_id 清理本脚本覆盖的种子路线再整段插入，可重复执行。
"""
from __future__ import annotations

import collections
import math
import sys


def load(path):
    routes, attractions, mode = [], [], "route"
    with open(path, encoding="utf-8", errors="ignore") as handle:
        for line in handle:
            line = line.rstrip("\n")
            if not line.strip():
                continue
            if line.strip() == "--SEP--":
                mode = "attr"
                continue
            parts = line.split("\t")
            if mode == "route":
                routes.append(parts)
            else:
                attractions.append(parts)
    return routes, attractions


def planar(a, b):
    """城市尺度用平面距离足够（误差 <0.5%），避免聚类时反复算三角函数。"""
    return math.hypot(a["lat"] - b["lat"], a["lng"] - b["lng"])


def nearest_neighbour_order(members):
    if len(members) <= 1:
        return members
    remaining = list(members)
    current = remaining.pop(0)
    tour = [current]
    while remaining:
        nxt = min(remaining, key=lambda item: planar(current, item))
        remaining.remove(nxt)
        tour.append(nxt)
        current = nxt
    return tour


def geo_cluster(pool, days, max_per_day=4):
    """地理聚类：按方位把同一天的景点聚在一起。

    不做硬性人数均衡——长城这种远离市区的景点单独成天反而更合理，
    只做「单日不超过 max_per_day 个」的上限控制，超出的把离中心最远的点挪到最近的空位。
    """
    k = min(days, len(pool))
    if k <= 1:
        return [nearest_neighbour_order(pool)]

    by_lng = sorted(pool, key=lambda item: item["lng"])
    centers = [dict(by_lng[min(len(by_lng) - 1, int(index * (len(by_lng) - 1) / max(1, k - 1)))])
               for index in range(k)]

    assignment = {}
    for _ in range(40):
        assignment = {}
        for point in pool:
            assignment[point["id"]] = min(range(k), key=lambda j: planar(point, centers[j]))
        for cluster in range(k):
            members = [p for p in pool if assignment.get(p["id"]) == cluster]
            if members:
                centers[cluster] = {
                    "lat": sum(m["lat"] for m in members) / len(members),
                    "lng": sum(m["lng"] for m in members) / len(members),
                }

    groups = {cluster: [p for p in pool if assignment.get(p["id"]) == cluster] for cluster in range(k)}
    # 上限控制：超出 max_per_day 的簇，把离簇中心最远的点交给最近的、未满的簇
    changed = True
    while changed:
        changed = False
        for cluster, members in list(groups.items()):
            if len(members) <= max_per_day:
                continue
            victim = max(members, key=lambda item: planar(item, centers[cluster]))
            candidates = [other for other in groups if other != cluster and len(groups[other]) < max_per_day]
            if not candidates:
                continue
            target = min(candidates, key=lambda other: planar(victim, centers[other]))
            groups[cluster].remove(victim)
            groups[target].append(victim)
            changed = True

    ordered = [nearest_neighbour_order(group) for _, group in sorted(groups.items()) if group]
    return ordered


def main():
    if len(sys.argv) != 2:
        print(__doc__, file=sys.stderr)
        return 1

    routes, attractions = load(sys.argv[1])
    by_city = collections.defaultdict(list)
    for row in attractions:
        if len(row) < 7:
            continue
        by_city[int(row[1])].append({
            "id": int(row[0]),
            "name": row[2],
            "rating": float(row[3] or 0),
            "lat": float(row[5] or 0),
            "lng": float(row[6] or 0),
        })

    route_ids, values, covered = [], [], []
    for row in routes:
        route_id, title, city_id, duration_days = int(row[0]), row[1], int(row[2]), int(row[3] or 1)
        pool = sorted(by_city.get(city_id, []), key=lambda item: -item["rating"])
        if not pool:
            continue
        target = min(max(2, duration_days * 2), len(pool))
        groups = geo_cluster(pool[:target], duration_days)
        route_ids.append(route_id)
        for day_index, group in enumerate(groups, start=1):
            for order, attraction in enumerate(group, start=1):
                values.append(f"({route_id}, {attraction['id']}, {day_index}, {order}, NULL, NOW())")
        covered.append((route_id, title, len(groups), sum(len(g) for g in groups)))

    lines = [
        "-- 种子路线的行程安排（route_attractions）",
        "-- 由 deploy/scripts/gen_route_schedule_seed.py 生成，请勿手改",
        "-- 策略：按「天数 × 2」从所属城市按评分取景点，带容量约束的 k-means 做地理聚类，",
        "--       天内最近邻排序，避免一天横穿城市。",
        "-- 幂等：先按 route_id 清理本脚本覆盖的种子路线，再整段插入。",
        "SET NAMES utf8mb4;",
        "",
        "DELETE FROM route_attractions WHERE route_id IN (" + ",".join(str(i) for i in sorted(route_ids)) + ");",
        "",
        "INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at) VALUES",
        ",\n".join(values) + ";",
        "",
        f"-- 覆盖结果：{len(covered)} 条路线，{len(values)} 条行程关联",
    ]
    print("\n".join(lines))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
