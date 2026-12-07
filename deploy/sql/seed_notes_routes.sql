-- 补充游记与路线种子数据（演示用）
-- 由 scripts/gen_note_route_seed.py 生成
-- 正文为演示文案，作者取现有演示用户

SET NAMES utf8mb4;

-- ---------- 北京 (city_id=1) ----------
INSERT INTO travel_note (user_id, title, content, cover_image, city_id, views_count, likes_count, comments_count, is_public)
SELECT * FROM (SELECT 1 AS user_id, '北京秋日银杏地图' AS title, '钓鱼台国宾馆外的银杏大道、三里屯东五街、地坛公园，三个点可以串成一条半日线。十一月上旬最好，晚了就只剩落叶。' AS content, 'https://picsum.photos/seed/travelimg-n103/800/500' AS cover_image, 1 AS city_id, 4200 AS views_count, 356 AS likes_count, 0 AS comments_count, TRUE AS is_public) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM travel_note WHERE city_id = 1 AND title = '北京秋日银杏地图');
INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status)
SELECT * FROM (SELECT '北京胡同漫步2日游' AS title, '南锣鼓巷+什刹海+雍和宫，走的是老城肌理' AS description, 1 AS city_id, 2 AS duration_days, '简单' AS difficulty, 'https://picsum.photos/seed/routeimg-c10/800/500' AS cover_image, 1 AS user_id, 1337 AS view_count, 203 AS like_count, TRUE AS is_public, 'PUBLISHED' AS status) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM route WHERE city_id = 1 AND title = '北京胡同漫步2日游');

-- ---------- 上海 (city_id=2) ----------
INSERT INTO travel_note (user_id, title, content, cover_image, city_id, views_count, likes_count, comments_count, is_public)
SELECT * FROM (SELECT 2 AS user_id, '上海梧桐区一日citywalk' AS title, '从武康大楼出发，沿武康路走到安福路，再拐进五原路。这一段没有景点，但每一栋房子都有故事。' AS content, 'https://picsum.photos/seed/travelimg-n106/800/500' AS cover_image, 2 AS city_id, 6100 AS views_count, 512 AS likes_count, 0 AS comments_count, TRUE AS is_public) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM travel_note WHERE city_id = 2 AND title = '上海梧桐区一日citywalk');
INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status)
SELECT * FROM (SELECT '上海文艺2日游' AS title, '西岸美术馆+武康路+田子坊，慢节奏看展逛街区' AS description, 2 AS city_id, 2 AS duration_days, '简单' AS difficulty, 'https://picsum.photos/seed/routeimg-c20/800/500' AS cover_image, 1 AS user_id, 1474 AS view_count, 226 AS like_count, TRUE AS is_public, 'PUBLISHED' AS status) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM route WHERE city_id = 2 AND title = '上海文艺2日游');

-- ---------- 广州 (city_id=3) ----------
INSERT INTO travel_note (user_id, title, content, cover_image, city_id, views_count, likes_count, comments_count, is_public)
SELECT * FROM (SELECT 3 AS user_id, '广州早茶从七点喝到十一点' AS title, '陶陶居、点都德、广州酒家都试了一遍。结论：想吃传统点心去陶陶居，想性价比高点去点都德，想宴客去广州酒家。' AS content, 'https://picsum.photos/seed/travelimg-n109/800/500' AS cover_image, 3 AS city_id, 5300 AS views_count, 478 AS likes_count, 0 AS comments_count, TRUE AS is_public) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM travel_note WHERE city_id = 3 AND title = '广州早茶从七点喝到十一点');
INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status)
SELECT * FROM (SELECT '广州老城2日游' AS title, '陈家祠+沙面+上下九，看岭南建筑吃老字号' AS description, 3 AS city_id, 2 AS duration_days, '简单' AS difficulty, 'https://picsum.photos/seed/routeimg-c30/800/500' AS cover_image, 1 AS user_id, 1611 AS view_count, 249 AS like_count, TRUE AS is_public, 'PUBLISHED' AS status) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM route WHERE city_id = 3 AND title = '广州老城2日游');

-- ---------- 深圳 (city_id=4) ----------
INSERT INTO travel_note (user_id, title, content, cover_image, city_id, views_count, likes_count, comments_count, is_public)
SELECT * FROM (SELECT 4 AS user_id, '深圳周末海边骑行' AS title, '深圳湾公园到红树林这一段约15公里，全程无机动车，日落时分的海面是最好看的。' AS content, 'https://picsum.photos/seed/travelimg-n112/800/500' AS cover_image, 4 AS city_id, 3900 AS views_count, 301 AS likes_count, 0 AS comments_count, TRUE AS is_public) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM travel_note WHERE city_id = 4 AND title = '深圳周末海边骑行');
INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status)
SELECT * FROM (SELECT '深圳山海2日游' AS title, '世界之窗+深圳湾公园+大鹏所城，一天城市一天海边' AS description, 4 AS city_id, 2 AS duration_days, '中等' AS difficulty, 'https://picsum.photos/seed/routeimg-c40/800/500' AS cover_image, 1 AS user_id, 1748 AS view_count, 272 AS like_count, TRUE AS is_public, 'PUBLISHED' AS status) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM route WHERE city_id = 4 AND title = '深圳山海2日游');

-- ---------- 成都 (city_id=5) ----------
INSERT INTO travel_note (user_id, title, content, cover_image, city_id, views_count, likes_count, comments_count, is_public)
SELECT * FROM (SELECT 4 AS user_id, '成都三天吃了十二顿' AS title, '从早上的肥肠粉到凌晨的火锅，把春熙路和玉林路都走了一遍。最推荐的其实是菜市场边上的小店。' AS content, 'https://picsum.photos/seed/travelimg-n115/800/500' AS cover_image, 5 AS city_id, 7200 AS views_count, 634 AS likes_count, 0 AS comments_count, TRUE AS is_public) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM travel_note WHERE city_id = 5 AND title = '成都三天吃了十二顿');
INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status)
SELECT * FROM (SELECT '成都熊猫2日游' AS title, '熊猫基地赶早+武侯祠锦里+青城山，动静结合' AS description, 5 AS city_id, 2 AS duration_days, '中等' AS difficulty, 'https://picsum.photos/seed/routeimg-c50/800/500' AS cover_image, 1 AS user_id, 1885 AS view_count, 295 AS like_count, TRUE AS is_public, 'PUBLISHED' AS status) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM route WHERE city_id = 5 AND title = '成都熊猫2日游');

-- ---------- 西安 (city_id=6) ----------
INSERT INTO travel_note (user_id, title, content, cover_image, city_id, views_count, likes_count, comments_count, is_public)
SELECT * FROM (SELECT 5 AS user_id, '西安城墙骑车一圈要多久' AS title, '实测13.7公里，边骑边拍用了两个小时。南门到西门段人最少，傍晚光线最好。' AS content, 'https://picsum.photos/seed/travelimg-n118/800/500' AS cover_image, 6 AS city_id, 5800 AS views_count, 467 AS likes_count, 0 AS comments_count, TRUE AS is_public) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM travel_note WHERE city_id = 6 AND title = '西安城墙骑车一圈要多久');
INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status)
SELECT * FROM (SELECT '西安古都3日游' AS title, '城墙+兵马俑+陕历博+回民街，历史与美食都覆盖' AS description, 6 AS city_id, 3 AS duration_days, '中等' AS difficulty, 'https://picsum.photos/seed/routeimg-c60/800/500' AS cover_image, 1 AS user_id, 2022 AS view_count, 318 AS like_count, TRUE AS is_public, 'PUBLISHED' AS status) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM route WHERE city_id = 6 AND title = '西安古都3日游');

-- ---------- 杭州 (city_id=7) ----------
INSERT INTO travel_note (user_id, title, content, cover_image, city_id, views_count, likes_count, comments_count, is_public)
SELECT * FROM (SELECT 6 AS user_id, '西湖不只有断桥' AS title, '从杨公堤到茅家埠这一圈游客少得多，秋天芦苇开的时候特别安静。骑车比走路效率高。' AS content, 'https://picsum.photos/seed/travelimg-n121/800/500' AS cover_image, 7 AS city_id, 6400 AS views_count, 521 AS likes_count, 0 AS comments_count, TRUE AS is_public) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM travel_note WHERE city_id = 7 AND title = '西湖不只有断桥');
INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status)
SELECT * FROM (SELECT '杭州西湖2日游' AS title, '西湖环湖+灵隐寺+西溪湿地，避开人挤人的路线' AS description, 7 AS city_id, 2 AS duration_days, '简单' AS difficulty, 'https://picsum.photos/seed/routeimg-c70/800/500' AS cover_image, 1 AS user_id, 2159 AS view_count, 341 AS like_count, TRUE AS is_public, 'PUBLISHED' AS status) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM route WHERE city_id = 7 AND title = '杭州西湖2日游');

-- ---------- 重庆 (city_id=8) ----------
INSERT INTO travel_note (user_id, title, content, cover_image, city_id, views_count, likes_count, comments_count, is_public)
SELECT * FROM (SELECT 7 AS user_id, '重庆三天吃了八家火锅' AS title, '珮姐、周师兄、朝天门都去了。锅底差异比想象中大，怕辣的建议直接点鸳鸯。' AS content, 'https://picsum.photos/seed/travelimg-n124/800/500' AS cover_image, 8 AS city_id, 8100 AS views_count, 702 AS likes_count, 0 AS comments_count, TRUE AS is_public) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM travel_note WHERE city_id = 8 AND title = '重庆三天吃了八家火锅');
INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status)
SELECT * FROM (SELECT '重庆山城2日游' AS title, '洪崖洞+长江索道+磁器口+李子坝，把立体城市走一遍' AS description, 8 AS city_id, 2 AS duration_days, '中等' AS difficulty, 'https://picsum.photos/seed/routeimg-c80/800/500' AS cover_image, 1 AS user_id, 2296 AS view_count, 364 AS like_count, TRUE AS is_public, 'PUBLISHED' AS status) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM route WHERE city_id = 8 AND title = '重庆山城2日游');

-- ---------- 苏州 (city_id=9) ----------
INSERT INTO travel_note (user_id, title, content, cover_image, city_id, views_count, likes_count, comments_count, is_public)
SELECT * FROM (SELECT 8 AS user_id, '苏州园林选哪个' AS title, '拙政园大而全但人多，留园精致人少一半，网师园夜游最有味道。时间有限就选留园。' AS content, 'https://picsum.photos/seed/travelimg-n127/800/500' AS cover_image, 9 AS city_id, 4700 AS views_count, 389 AS likes_count, 0 AS comments_count, TRUE AS is_public) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM travel_note WHERE city_id = 9 AND title = '苏州园林选哪个');
INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status)
SELECT * FROM (SELECT '苏州园林2日游' AS title, '拙政园+留园+平江路+苏州博物馆' AS description, 9 AS city_id, 2 AS duration_days, '简单' AS difficulty, 'https://picsum.photos/seed/routeimg-c90/800/500' AS cover_image, 1 AS user_id, 2433 AS view_count, 387 AS like_count, TRUE AS is_public, 'PUBLISHED' AS status) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM route WHERE city_id = 9 AND title = '苏州园林2日游');

-- ---------- 南京 (city_id=10) ----------
INSERT INTO travel_note (user_id, title, content, cover_image, city_id, views_count, likes_count, comments_count, is_public)
SELECT * FROM (SELECT 12 AS user_id, '南京梧桐大道走九遍' AS title, '陵园路、北京西路、颐和路，三条梧桐大道各有各的样子。秋天的下午最好，光会从叶子缝里漏下来。' AS content, 'https://picsum.photos/seed/travelimg-n130/800/500' AS cover_image, 10 AS city_id, 6900 AS views_count, 578 AS likes_count, 0 AS comments_count, TRUE AS is_public) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM travel_note WHERE city_id = 10 AND title = '南京梧桐大道走九遍');
INSERT INTO travel_note (user_id, title, content, cover_image, city_id, views_count, likes_count, comments_count, is_public)
SELECT * FROM (SELECT 15 AS user_id, '南京两天吃住行实测' AS title, '住在夫子庙附近最方便，早上鸭血粉丝汤，中午大牌档，晚上秦淮河夜游。地铁很密，基本不用打车。' AS content, 'https://picsum.photos/seed/travelimg-n131/800/500' AS cover_image, 10 AS city_id, 4200 AS views_count, 336 AS likes_count, 0 AS comments_count, TRUE AS is_public) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM travel_note WHERE city_id = 10 AND title = '南京两天吃住行实测');
INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status)
SELECT * FROM (SELECT '南京金陵2日游' AS title, '中山陵+明孝陵+夫子庙+南京博物院，历史线和烟火气都有' AS description, 10 AS city_id, 2 AS duration_days, '中等' AS difficulty, 'https://picsum.photos/seed/routeimg-c100/800/500' AS cover_image, 1 AS user_id, 2570 AS view_count, 410 AS like_count, TRUE AS is_public, 'PUBLISHED' AS status) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM route WHERE city_id = 10 AND title = '南京金陵2日游');

-- ---------- 武汉 (city_id=11) ----------
INSERT INTO travel_note (user_id, title, content, cover_image, city_id, views_count, likes_count, comments_count, is_public)
SELECT * FROM (SELECT 11 AS user_id, '武汉过早一个月不重样' AS title, '热干面、豆皮、汤包、面窝、糊汤粉……户部巷是游客版，本地人更多去粮道街和吉庆街。' AS content, 'https://picsum.photos/seed/travelimg-n133/800/500' AS cover_image, 11 AS city_id, 5600 AS views_count, 445 AS likes_count, 0 AS comments_count, TRUE AS is_public) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM travel_note WHERE city_id = 11 AND title = '武汉过早一个月不重样');
INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status)
SELECT * FROM (SELECT '武汉江城2日游' AS title, '黄鹤楼+户部巷+东湖+湖北省博物馆' AS description, 11 AS city_id, 2 AS duration_days, '简单' AS difficulty, 'https://picsum.photos/seed/routeimg-c110/800/500' AS cover_image, 1 AS user_id, 2707 AS view_count, 433 AS like_count, TRUE AS is_public, 'PUBLISHED' AS status) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM route WHERE city_id = 11 AND title = '武汉江城2日游');

-- ---------- 长沙 (city_id=12) ----------
INSERT INTO travel_note (user_id, title, content, cover_image, city_id, views_count, likes_count, comments_count, is_public)
SELECT * FROM (SELECT 9 AS user_id, '长沙两天一夜吃垮自己' AS title, '费大厨的辣椒炒肉确实下饭，文和友更适合拍照，黑色经典臭豆腐排队比想象中短。' AS content, 'https://picsum.photos/seed/travelimg-n136/800/500' AS cover_image, 12 AS city_id, 6300 AS views_count, 512 AS likes_count, 0 AS comments_count, TRUE AS is_public) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM travel_note WHERE city_id = 12 AND title = '长沙两天一夜吃垮自己');
INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status)
SELECT * FROM (SELECT '长沙夜宵2日游' AS title, '岳麓山+橘子洲+太平老街+解放西路' AS description, 12 AS city_id, 2 AS duration_days, '简单' AS difficulty, 'https://picsum.photos/seed/routeimg-c120/800/500' AS cover_image, 1 AS user_id, 2844 AS view_count, 456 AS like_count, TRUE AS is_public, 'PUBLISHED' AS status) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM route WHERE city_id = 12 AND title = '长沙夜宵2日游');

-- ---------- 厦门 (city_id=13) ----------
INSERT INTO travel_note (user_id, title, content, cover_image, city_id, views_count, likes_count, comments_count, is_public)
SELECT * FROM (SELECT 13 AS user_id, '厦门鼓浪屿住一晚值不值' AS title, '白天人潮退去之后，岛上是另一个样子。民宿贵但值得，早上六点的日光岩几乎没人。' AS content, 'https://picsum.photos/seed/travelimg-n139/800/500' AS cover_image, 13 AS city_id, 5900 AS views_count, 486 AS likes_count, 0 AS comments_count, TRUE AS is_public) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM travel_note WHERE city_id = 13 AND title = '厦门鼓浪屿住一晚值不值');
INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status)
SELECT * FROM (SELECT '厦门海岛2日游' AS title, '鼓浪屿+厦门大学+环岛路+曾厝垵' AS description, 13 AS city_id, 2 AS duration_days, '简单' AS difficulty, 'https://picsum.photos/seed/routeimg-c130/800/500' AS cover_image, 1 AS user_id, 2981 AS view_count, 479 AS like_count, TRUE AS is_public, 'PUBLISHED' AS status) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM route WHERE city_id = 13 AND title = '厦门海岛2日游');

-- ---------- 青岛 (city_id=14) ----------
INSERT INTO travel_note (user_id, title, content, cover_image, city_id, views_count, likes_count, comments_count, is_public)
SELECT * FROM (SELECT 10 AS user_id, '青岛啤酒博物馆喝到微醺' AS title, '门票含两杯原浆，出来正好赶上傍晚。旁边就是登州路啤酒街，可以顺路吃个烤鱿鱼。' AS content, 'https://picsum.photos/seed/travelimg-n142/800/500' AS cover_image, 14 AS city_id, 4500 AS views_count, 372 AS likes_count, 0 AS comments_count, TRUE AS is_public) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM travel_note WHERE city_id = 14 AND title = '青岛啤酒博物馆喝到微醺');
INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status)
SELECT * FROM (SELECT '青岛海滨2日游' AS title, '栈桥+八大关+崂山+啤酒博物馆' AS description, 14 AS city_id, 2 AS duration_days, '中等' AS difficulty, 'https://picsum.photos/seed/routeimg-c140/800/500' AS cover_image, 1 AS user_id, 3118 AS view_count, 502 AS like_count, TRUE AS is_public, 'PUBLISHED' AS status) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM route WHERE city_id = 14 AND title = '青岛海滨2日游');

-- ---------- 昆明 (city_id=15) ----------
INSERT INTO travel_note (user_id, title, content, cover_image, city_id, views_count, likes_count, comments_count, is_public)
SELECT * FROM (SELECT 14 AS user_id, '昆明冬天去看海鸥' AS title, '翠湖和滇池大坝都能看到红嘴鸥，十一月到次年三月最多。带点面包，它们会飞到你手上。' AS content, 'https://picsum.photos/seed/travelimg-n145/800/500' AS cover_image, 15 AS city_id, 5100 AS views_count, 423 AS likes_count, 0 AS comments_count, TRUE AS is_public) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM travel_note WHERE city_id = 15 AND title = '昆明冬天去看海鸥');
INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status)
SELECT * FROM (SELECT '昆明春城2日游' AS title, '石林+滇池+翠湖+民族村' AS description, 15 AS city_id, 2 AS duration_days, '简单' AS difficulty, 'https://picsum.photos/seed/routeimg-c150/800/500' AS cover_image, 1 AS user_id, 3255 AS view_count, 525 AS like_count, TRUE AS is_public, 'PUBLISHED' AS status) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM route WHERE city_id = 15 AND title = '昆明春城2日游');

-- 新增游记 16 篇，路线 15 条
SELECT c.name AS city, COUNT(DISTINCT n.id) AS notes, COUNT(DISTINCT r.id) AS routes FROM city c LEFT JOIN travel_note n ON n.city_id = c.id LEFT JOIN route r ON r.city_id = c.id GROUP BY c.id ORDER BY c.id;