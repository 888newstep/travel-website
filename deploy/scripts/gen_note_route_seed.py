# -*- coding: utf-8 -*-
"""补充游记与路线种子数据（演示用）。

目标：让每个城市在「游记」和「路线」两个页面上都至少有一条内容，
而不是点进去发现只有一个北京。

用法：python gen_note_route_seed.py > ../sql/seed_notes_routes.sql
"""
import sys

# city_id -> (城市名, [(游记标题, 正文, 作者user_id, 浏览, 点赞)], [(路线标题, 描述, 天数, 难度)])
DATA = {
    1: ("北京", [
        ("北京秋日银杏地图", "钓鱼台国宾馆外的银杏大道、三里屯东五街、地坛公园，三个点可以串成一条半日线。十一月上旬最好，晚了就只剩落叶。", 1, 4200, 356),
    ], [
        ("北京胡同漫步2日游", "南锣鼓巷+什刹海+雍和宫，走的是老城肌理", 2, "简单"),
    ]),
    2: ("上海", [
        ("上海梧桐区一日citywalk", "从武康大楼出发，沿武康路走到安福路，再拐进五原路。这一段没有景点，但每一栋房子都有故事。", 2, 6100, 512),
    ], [
        ("上海文艺2日游", "西岸美术馆+武康路+田子坊，慢节奏看展逛街区", 2, "简单"),
    ]),
    3: ("广州", [
        ("广州早茶从七点喝到十一点", "陶陶居、点都德、广州酒家都试了一遍。结论：想吃传统点心去陶陶居，想性价比高点去点都德，想宴客去广州酒家。", 3, 5300, 478),
    ], [
        ("广州老城2日游", "陈家祠+沙面+上下九，看岭南建筑吃老字号", 2, "简单"),
    ]),
    4: ("深圳", [
        ("深圳周末海边骑行", "深圳湾公园到红树林这一段约15公里，全程无机动车，日落时分的海面是最好看的。", 4, 3900, 301),
    ], [
        ("深圳山海2日游", "世界之窗+深圳湾公园+大鹏所城，一天城市一天海边", 2, "中等"),
    ]),
    5: ("成都", [
        ("成都三天吃了十二顿", "从早上的肥肠粉到凌晨的火锅，把春熙路和玉林路都走了一遍。最推荐的其实是菜市场边上的小店。", 4, 7200, 634),
    ], [
        ("成都熊猫2日游", "熊猫基地赶早+武侯祠锦里+青城山，动静结合", 2, "中等"),
    ]),
    6: ("西安", [
        ("西安城墙骑车一圈要多久", "实测13.7公里，边骑边拍用了两个小时。南门到西门段人最少，傍晚光线最好。", 5, 5800, 467),
    ], [
        ("西安古都3日游", "城墙+兵马俑+陕历博+回民街，历史与美食都覆盖", 3, "中等"),
    ]),
    7: ("杭州", [
        ("西湖不只有断桥", "从杨公堤到茅家埠这一圈游客少得多，秋天芦苇开的时候特别安静。骑车比走路效率高。", 6, 6400, 521),
    ], [
        ("杭州西湖2日游", "西湖环湖+灵隐寺+西溪湿地，避开人挤人的路线", 2, "简单"),
    ]),
    8: ("重庆", [
        ("重庆三天吃了八家火锅", "珮姐、周师兄、朝天门都去了。锅底差异比想象中大，怕辣的建议直接点鸳鸯。", 7, 8100, 702),
    ], [
        ("重庆山城2日游", "洪崖洞+长江索道+磁器口+李子坝，把立体城市走一遍", 2, "中等"),
    ]),
    9: ("苏州", [
        ("苏州园林选哪个", "拙政园大而全但人多，留园精致人少一半，网师园夜游最有味道。时间有限就选留园。", 8, 4700, 389),
    ], [
        ("苏州园林2日游", "拙政园+留园+平江路+苏州博物馆", 2, "简单"),
    ]),
    10: ("南京", [
        ("南京梧桐大道走九遍", "陵园路、北京西路、颐和路，三条梧桐大道各有各的样子。秋天的下午最好，光会从叶子缝里漏下来。", 12, 6900, 578),
        ("南京两天吃住行实测", "住在夫子庙附近最方便，早上鸭血粉丝汤，中午大牌档，晚上秦淮河夜游。地铁很密，基本不用打车。", 15, 4200, 336),
    ], [
        ("南京金陵2日游", "中山陵+明孝陵+夫子庙+南京博物院，历史线和烟火气都有", 2, "中等"),
    ]),
    11: ("武汉", [
        ("武汉过早一个月不重样", "热干面、豆皮、汤包、面窝、糊汤粉……户部巷是游客版，本地人更多去粮道街和吉庆街。", 11, 5600, 445),
    ], [
        ("武汉江城2日游", "黄鹤楼+户部巷+东湖+湖北省博物馆", 2, "简单"),
    ]),
    12: ("长沙", [
        ("长沙两天一夜吃垮自己", "费大厨的辣椒炒肉确实下饭，文和友更适合拍照，黑色经典臭豆腐排队比想象中短。", 9, 6300, 512),
    ], [
        ("长沙夜宵2日游", "岳麓山+橘子洲+太平老街+解放西路", 2, "简单"),
    ]),
    13: ("厦门", [
        ("厦门鼓浪屿住一晚值不值", "白天人潮退去之后，岛上是另一个样子。民宿贵但值得，早上六点的日光岩几乎没人。", 13, 5900, 486),
    ], [
        ("厦门海岛2日游", "鼓浪屿+厦门大学+环岛路+曾厝垵", 2, "简单"),
    ]),
    14: ("青岛", [
        ("青岛啤酒博物馆喝到微醺", "门票含两杯原浆，出来正好赶上傍晚。旁边就是登州路啤酒街，可以顺路吃个烤鱿鱼。", 10, 4500, 372),
    ], [
        ("青岛海滨2日游", "栈桥+八大关+崂山+啤酒博物馆", 2, "中等"),
    ]),
    15: ("昆明", [
        ("昆明冬天去看海鸥", "翠湖和滇池大坝都能看到红嘴鸥，十一月到次年三月最多。带点面包，它们会飞到你手上。", 14, 5100, 423),
    ], [
        ("昆明春城2日游", "石林+滇池+翠湖+民族村", 2, "简单"),
    ]),
}


def esc(t: str) -> str:
    return t.replace("\\", "\\\\").replace("'", "''")


def main() -> int:
    out = ["-- 补充游记与路线种子数据（演示用）",
           "-- 由 scripts/gen_note_route_seed.py 生成",
           "-- 正文为演示文案，作者取现有演示用户", "",
           "SET NAMES utf8mb4;", ""]

    n_notes = 0
    n_routes = 0
    for city_id, (city_name, notes, routes) in DATA.items():
        out.append(f"-- ---------- {city_name} (city_id={city_id}) ----------")

        for idx, (title, content, uid, views, likes) in enumerate(notes):
            seed = f"travelimg-n{100 + city_id * 3 + idx}"
            out.append(
                "INSERT INTO travel_note (user_id, title, content, cover_image, city_id, "
                "views_count, likes_count, comments_count, is_public)\n"
                "SELECT * FROM (SELECT "
                f"{uid} AS user_id, '{esc(title)}' AS title, '{esc(content)}' AS content, "
                f"'https://picsum.photos/seed/{seed}/800/500' AS cover_image, {city_id} AS city_id, "
                f"{views} AS views_count, {likes} AS likes_count, 0 AS comments_count, TRUE AS is_public"
                ") AS tmp\n"
                f"WHERE NOT EXISTS (SELECT 1 FROM travel_note WHERE city_id = {city_id} "
                f"AND title = '{esc(title)}');"
            )
            n_notes += 1

        for idx, (title, desc, days, level) in enumerate(routes):
            seed = f"routeimg-c{city_id}{idx}"
            out.append(
                "INSERT INTO route (title, description, city_id, duration_days, difficulty, "
                "cover_image, user_id, view_count, like_count, is_public, status)\n"
                "SELECT * FROM (SELECT "
                f"'{esc(title)}' AS title, '{esc(desc)}' AS description, {city_id} AS city_id, "
                f"{days} AS duration_days, '{level}' AS difficulty, "
                f"'https://picsum.photos/seed/{seed}/800/500' AS cover_image, 1 AS user_id, "
                f"{1200 + city_id * 137} AS view_count, {180 + city_id * 23} AS like_count, "
                "TRUE AS is_public, 'PUBLISHED' AS status"
                ") AS tmp\n"
                f"WHERE NOT EXISTS (SELECT 1 FROM route WHERE city_id = {city_id} "
                f"AND title = '{esc(title)}');"
            )
            n_routes += 1

        out.append("")

    out.append(f"-- 新增游记 {n_notes} 篇，路线 {n_routes} 条")
    out.append("SELECT c.name AS city, COUNT(DISTINCT n.id) AS notes, COUNT(DISTINCT r.id) AS routes "
               "FROM city c LEFT JOIN travel_note n ON n.city_id = c.id "
               "LEFT JOIN route r ON r.city_id = c.id GROUP BY c.id ORDER BY c.id;")
    sys.stdout.write("\n".join(out))
    return 0


if __name__ == "__main__":
    sys.exit(main())
