-- 主题路线扩充：每城新增 2 条，路线总数 29 → 59
-- 由 deploy/scripts/gen_content_seed.py 生成，按 (city_id, title) 判重，可重复执行
SET NAMES utf8mb4;

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '北京亲子4日游', '故宫看文物、科技馆做互动、动物园看熊猫，四天把北京最亲子的一面串起来。每天只安排两到三个点，留足午休和自由活动时间，适合带 6-12 岁孩子出行。', 1, 4, '简单', NULL, 2, 937, 89, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '北京亲子4日游' AND city_id = 1);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '北京夜游1日游', '白天休整，傍晚从什刹海出发，沿后海酒吧街走到烟袋斜街，再登景山看紫禁城日落，最后到前门大街吃夜宵。适合落地当天或转车前的碎片时间。', 1, 1, '简单', NULL, 2, 937, 89, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '北京夜游1日游' AND city_id = 1);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '上海城市漫步3日游', '武康路看老洋房、田子坊钻弄堂、外滩看万国建筑，再用一天去博物馆和豫园补上人文线。全程以步行为主，日均一万五千步，建议穿舒适的鞋。', 2, 3, '简单', NULL, 3, 1074, 118, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '上海城市漫步3日游' AND city_id = 2);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '上海博物馆1日游', '以上海博物馆为核心，上午看青铜与书画，下午沿人民广场走到外滩收尾。适合下雨天或想避开人流的行程，室内为主、体力负担小。', 2, 1, '简单', NULL, 3, 1074, 118, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '上海博物馆1日游' AND city_id = 2);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '广州亲子3日游', '长隆野生动物世界占一整天，另外两天安排越秀公园、白云山与上下九。节奏宽松，兼顾动物、绿地和老城小吃，孩子体力跟得上。', 3, 3, '简单', NULL, 4, 1211, 147, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '广州亲子3日游' AND city_id = 3);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '广州夜景1日游', '傍晚登广州塔看珠江日落，下塔后沿花城广场散步，再坐一次珠江夜游。适合出差或转机时快速感受广州，全程约五小时。', 3, 1, '简单', NULL, 4, 1211, 147, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '广州夜景1日游' AND city_id = 3);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '深圳亲子2日游', '第一天世界之窗看微缩景观与夜场演出，第二天深圳湾公园骑行看候鸟。两个点都在地铁沿线，行程轻松不折腾。', 4, 2, '简单', NULL, 5, 1348, 176, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '深圳亲子2日游' AND city_id = 4);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '深圳海岸1日游', '从大鹏所城看明代海防遗迹，下午到较场尾海滩玩水，傍晚回程看海上日落。适合周末自驾，记得带防晒和换洗衣物。', 4, 1, '简单', NULL, 5, 1348, 176, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '深圳海岸1日游' AND city_id = 4);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '成都美食3日游', '三天以吃为主：宽窄巷子吃小吃、玉林路吃火锅、建设路吃串串，中间穿插武侯祠与锦里散步消食。建议每天只排一个景点，把胃口留给饭点。', 5, 3, '简单', NULL, 6, 1485, 205, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '成都美食3日游' AND city_id = 5);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '成都近郊2日游', '第一天都江堰看两千年水利工程，第二天上青城山前山看道观。适合想离开市区的人，两天车程都在两小时内。', 5, 2, '中等', NULL, 6, 1485, 205, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '成都近郊2日游' AND city_id = 5);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '西安亲子4日游', '兵马俑、城墙骑行、陕西历史博物馆各占半天，再留一天去回民街与大唐不夜城。知识点密集但节奏不赶，适合带孩子做一次历史现场课。', 6, 4, '简单', NULL, 7, 1622, 234, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '西安亲子4日游' AND city_id = 6);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '西安夜游1日游', '傍晚登城墙看落日，下城后逛回民街吃晚饭，最后到大唐不夜城看灯与表演。三个点距离近，步行加地铁即可完成。', 6, 1, '简单', NULL, 7, 1622, 234, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '西安夜游1日游' AND city_id = 6);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '杭州亲子3日游', '西湖坐船与骑行占一天，西溪湿地看芦苇与小动物占一天，第三天去宋城看演出。路线平坦、推车友好，适合带小孩慢玩。', 7, 3, '简单', NULL, 8, 1759, 263, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '杭州亲子3日游' AND city_id = 7);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '杭州山寺1日游', '上午灵隐寺看飞来峰造像，下午沿北高峰或九溪徒步，傍晚回西湖边喝茶。适合喜欢安静的游客，建议穿徒步鞋。', 7, 1, '中等', NULL, 8, 1759, 263, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '杭州山寺1日游' AND city_id = 7);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '重庆美食2日游', '第一天洪崖洞与解放碑一线，晚上吃火锅；第二天磁器口古镇吃小吃，再去鹅岭二厂看江景。上坡下坎较多，鞋一定要好走。', 8, 2, '简单', NULL, 9, 1896, 292, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '重庆美食2日游' AND city_id = 8);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '重庆自然3日游', '主城一天看夜景与轻轨穿楼，另两天去武隆天生三桥与仙女山。自然线需要早出发，建议提前订好往返车票。', 8, 3, '中等', NULL, 9, 1896, 292, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '重庆自然3日游' AND city_id = 8);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '苏州水乡3日游', '拙政园与苏州博物馆一天，虎丘与山塘街一天，第三天去同里古镇住一晚。园林与古镇搭配，节奏慢、拍照点多。', 9, 3, '简单', NULL, 10, 2033, 321, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '苏州水乡3日游' AND city_id = 9);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '苏州古城1日游', '从拙政园开园进，中午平江路吃面，下午留园看建筑，傍晚到山塘街收尾。四个点都在老城内，步行加地铁即可串联。', 9, 1, '简单', NULL, 10, 2033, 321, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '苏州古城1日游' AND city_id = 9);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '南京亲子3日游', '中山陵与音乐台半天，红山动物园半天，再加玄武湖划船与科技馆。整体坡度小、休息点多，适合带学龄儿童。', 10, 3, '简单', NULL, 11, 2170, 350, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '南京亲子3日游' AND city_id = 10);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '南京秋色2日游', '第一天明孝陵石象路看银杏，第二天栖霞山赏红枫，中间穿插玄武湖与老门东。11 月中下旬最合适，建议避开周末上午的人流高峰。', 10, 2, '简单', NULL, 11, 2170, 350, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '南京秋色2日游' AND city_id = 10);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '武汉美食2日游', '户部巷吃早点、吉庆街吃夜宵，中间穿插黄鹤楼与汉口江滩。武汉过早文化是重点，建议每天留出两小时专门吃。', 11, 2, '简单', NULL, 12, 2307, 379, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '武汉美食2日游' AND city_id = 11);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '武汉湖光2日游', '第一天东湖绿道骑行到磨山，第二天武汉大学看建筑再到湖北省博看编钟。湖线风景开阔，春天樱花季记得提前预约。', 11, 2, '简单', NULL, 12, 2307, 379, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '武汉湖光2日游' AND city_id = 11);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '长沙亲子3日游', '岳麓山与岳麓书院一天，橘子洲头与湘江游船一天，第三天去长沙世界之窗。体力消耗适中，适合家庭出游。', 12, 3, '简单', NULL, 13, 2444, 408, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '长沙亲子3日游' AND city_id = 12);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '长沙人文2日游', '湖南省博物馆看马王堆占半天，岳麓书院与爱晚亭半天，晚上逛太平老街。人文线室内外结合，雨天也能走。', 12, 2, '简单', NULL, 13, 2444, 408, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '长沙人文2日游' AND city_id = 12);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '厦门亲子3日游', '鼓浪屿一天、环岛路骑行一天、厦门科技馆或胡里山炮台一天。岛上坡多台阶多，带娃建议轻装并避开节假日。', 13, 3, '简单', NULL, 14, 2581, 437, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '厦门亲子3日游' AND city_id = 13);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '厦门环岛1日游', '从白城沙滩出发沿海骑行到黄厝，中午在曾厝垵吃饭，傍晚回胡里山炮台看海。全程沿海，风大注意防晒。', 13, 1, '简单', NULL, 14, 2581, 437, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '厦门环岛1日游' AND city_id = 13);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '青岛亲子2日游', '第一天栈桥与海水浴场玩沙，第二天啤酒博物馆与五四广场。两个点都在市区沿海一线，适合带小孩的短途。', 14, 2, '简单', NULL, 15, 2718, 66, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '青岛亲子2日游' AND city_id = 14);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '青岛山海3日游', '市区一天看栈桥与八大关，另两天去崂山太清与仰口。崂山线路需要体力，建议穿运动鞋并带足饮水。', 14, 3, '中等', NULL, 15, 2718, 66, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '青岛山海3日游' AND city_id = 14);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '昆明民族3日游', '云南民族村看村寨与歌舞一天，滇池海埂大坝喂鸥半天，其余时间逛翠湖与金马碧鸡坊。11 月到次年 3 月是观鸥季。', 15, 3, '简单', NULL, 1, 2855, 95, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '昆明民族3日游' AND city_id = 15);

INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public, status, version, created_at, updated_at)
SELECT '昆明自然2日游', '第一天石林看喀斯特地貌，第二天西山龙门俯瞰滇池。石林景区较大，建议请讲解并预留三小时。', 15, 2, '中等', NULL, 1, 2855, 95, 1, 'PUBLISHED', 0, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE title = '昆明自然2日游' AND city_id = 15);

-- 重算这些路线的行程：先清理再插入，避免重复运行叠加
DELETE ra FROM route_attractions ra JOIN route r ON r.id = ra.route_id WHERE r.title IN ('北京亲子4日游', '北京夜游1日游', '上海城市漫步3日游', '上海博物馆1日游', '广州亲子3日游', '广州夜景1日游', '深圳亲子2日游', '深圳海岸1日游', '成都美食3日游', '成都近郊2日游', '西安亲子4日游', '西安夜游1日游', '杭州亲子3日游', '杭州山寺1日游', '重庆美食2日游', '重庆自然3日游', '苏州水乡3日游', '苏州古城1日游', '南京亲子3日游', '南京秋色2日游', '武汉美食2日游', '武汉湖光2日游', '长沙亲子3日游', '长沙人文2日游', '厦门亲子3日游', '厦门环岛1日游', '青岛亲子2日游', '青岛山海3日游', '昆明民族3日游', '昆明自然2日游');

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 2, 1, 1, NULL, NOW() FROM route r WHERE r.title = '北京亲子4日游' AND r.city_id = 1;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 21, 2, 1, NULL, NOW() FROM route r WHERE r.title = '北京亲子4日游' AND r.city_id = 1;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 23, 2, 2, NULL, NOW() FROM route r WHERE r.title = '北京亲子4日游' AND r.city_id = 1;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 1, 3, 1, NULL, NOW() FROM route r WHERE r.title = '北京亲子4日游' AND r.city_id = 1;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 22, 3, 2, NULL, NOW() FROM route r WHERE r.title = '北京亲子4日游' AND r.city_id = 1;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 3, 3, 3, NULL, NOW() FROM route r WHERE r.title = '北京亲子4日游' AND r.city_id = 1;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 25, 3, 4, NULL, NOW() FROM route r WHERE r.title = '北京亲子4日游' AND r.city_id = 1;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 26, 4, 1, NULL, NOW() FROM route r WHERE r.title = '北京亲子4日游' AND r.city_id = 1;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 1, 1, 1, NULL, NOW() FROM route r WHERE r.title = '北京夜游1日游' AND r.city_id = 1;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 2, 1, 2, NULL, NOW() FROM route r WHERE r.title = '北京夜游1日游' AND r.city_id = 1;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 31, 1, 1, NULL, NOW() FROM route r WHERE r.title = '上海城市漫步3日游' AND r.city_id = 2;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 5, 2, 1, NULL, NOW() FROM route r WHERE r.title = '上海城市漫步3日游' AND r.city_id = 2;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 27, 2, 2, NULL, NOW() FROM route r WHERE r.title = '上海城市漫步3日游' AND r.city_id = 2;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 29, 2, 3, NULL, NOW() FROM route r WHERE r.title = '上海城市漫步3日游' AND r.city_id = 2;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 32, 2, 4, NULL, NOW() FROM route r WHERE r.title = '上海城市漫步3日游' AND r.city_id = 2;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 4, 3, 1, NULL, NOW() FROM route r WHERE r.title = '上海城市漫步3日游' AND r.city_id = 2;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 5, 1, 1, NULL, NOW() FROM route r WHERE r.title = '上海博物馆1日游' AND r.city_id = 2;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 29, 1, 2, NULL, NOW() FROM route r WHERE r.title = '上海博物馆1日游' AND r.city_id = 2;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 34, 1, 1, NULL, NOW() FROM route r WHERE r.title = '广州亲子3日游' AND r.city_id = 3;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 36, 1, 2, NULL, NOW() FROM route r WHERE r.title = '广州亲子3日游' AND r.city_id = 3;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 33, 1, 3, NULL, NOW() FROM route r WHERE r.title = '广州亲子3日游' AND r.city_id = 3;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 6, 2, 1, NULL, NOW() FROM route r WHERE r.title = '广州亲子3日游' AND r.city_id = 3;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 35, 2, 2, NULL, NOW() FROM route r WHERE r.title = '广州亲子3日游' AND r.city_id = 3;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 38, 3, 1, NULL, NOW() FROM route r WHERE r.title = '广州亲子3日游' AND r.city_id = 3;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 6, 1, 1, NULL, NOW() FROM route r WHERE r.title = '广州夜景1日游' AND r.city_id = 3;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 34, 1, 2, NULL, NOW() FROM route r WHERE r.title = '广州夜景1日游' AND r.city_id = 3;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 40, 1, 1, NULL, NOW() FROM route r WHERE r.title = '深圳亲子2日游' AND r.city_id = 4;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 41, 1, 2, NULL, NOW() FROM route r WHERE r.title = '深圳亲子2日游' AND r.city_id = 4;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 43, 1, 3, NULL, NOW() FROM route r WHERE r.title = '深圳亲子2日游' AND r.city_id = 4;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 42, 2, 1, NULL, NOW() FROM route r WHERE r.title = '深圳亲子2日游' AND r.city_id = 4;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 40, 1, 1, NULL, NOW() FROM route r WHERE r.title = '深圳海岸1日游' AND r.city_id = 4;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 43, 1, 2, NULL, NOW() FROM route r WHERE r.title = '深圳海岸1日游' AND r.city_id = 4;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 8, 1, 1, NULL, NOW() FROM route r WHERE r.title = '成都美食3日游' AND r.city_id = 5;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 49, 1, 2, NULL, NOW() FROM route r WHERE r.title = '成都美食3日游' AND r.city_id = 5;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 7, 2, 1, NULL, NOW() FROM route r WHERE r.title = '成都美食3日游' AND r.city_id = 5;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 46, 2, 2, NULL, NOW() FROM route r WHERE r.title = '成都美食3日游' AND r.city_id = 5;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 48, 2, 3, NULL, NOW() FROM route r WHERE r.title = '成都美食3日游' AND r.city_id = 5;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 45, 3, 1, NULL, NOW() FROM route r WHERE r.title = '成都美食3日游' AND r.city_id = 5;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 8, 1, 1, NULL, NOW() FROM route r WHERE r.title = '成都近郊2日游' AND r.city_id = 5;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 49, 1, 2, NULL, NOW() FROM route r WHERE r.title = '成都近郊2日游' AND r.city_id = 5;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 45, 2, 1, NULL, NOW() FROM route r WHERE r.title = '成都近郊2日游' AND r.city_id = 5;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 7, 2, 2, NULL, NOW() FROM route r WHERE r.title = '成都近郊2日游' AND r.city_id = 5;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 50, 1, 1, NULL, NOW() FROM route r WHERE r.title = '西安亲子4日游' AND r.city_id = 6;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 53, 1, 2, NULL, NOW() FROM route r WHERE r.title = '西安亲子4日游' AND r.city_id = 6;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 52, 2, 1, NULL, NOW() FROM route r WHERE r.title = '西安亲子4日游' AND r.city_id = 6;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 10, 3, 1, NULL, NOW() FROM route r WHERE r.title = '西安亲子4日游' AND r.city_id = 6;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 54, 3, 2, NULL, NOW() FROM route r WHERE r.title = '西安亲子4日游' AND r.city_id = 6;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 9, 4, 1, NULL, NOW() FROM route r WHERE r.title = '西安亲子4日游' AND r.city_id = 6;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 51, 4, 2, NULL, NOW() FROM route r WHERE r.title = '西安亲子4日游' AND r.city_id = 6;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 9, 1, 1, NULL, NOW() FROM route r WHERE r.title = '西安夜游1日游' AND r.city_id = 6;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 52, 1, 2, NULL, NOW() FROM route r WHERE r.title = '西安夜游1日游' AND r.city_id = 6;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 55, 1, 1, NULL, NOW() FROM route r WHERE r.title = '杭州亲子3日游' AND r.city_id = 7;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 59, 2, 1, NULL, NOW() FROM route r WHERE r.title = '杭州亲子3日游' AND r.city_id = 7;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 11, 3, 1, NULL, NOW() FROM route r WHERE r.title = '杭州亲子3日游' AND r.city_id = 7;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 12, 3, 2, NULL, NOW() FROM route r WHERE r.title = '杭州亲子3日游' AND r.city_id = 7;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 56, 3, 3, NULL, NOW() FROM route r WHERE r.title = '杭州亲子3日游' AND r.city_id = 7;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 57, 3, 4, NULL, NOW() FROM route r WHERE r.title = '杭州亲子3日游' AND r.city_id = 7;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 11, 1, 1, NULL, NOW() FROM route r WHERE r.title = '杭州山寺1日游' AND r.city_id = 7;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 12, 1, 2, NULL, NOW() FROM route r WHERE r.title = '杭州山寺1日游' AND r.city_id = 7;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 13, 1, 1, NULL, NOW() FROM route r WHERE r.title = '重庆美食2日游' AND r.city_id = 8;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 60, 1, 2, NULL, NOW() FROM route r WHERE r.title = '重庆美食2日游' AND r.city_id = 8;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 61, 1, 3, NULL, NOW() FROM route r WHERE r.title = '重庆美食2日游' AND r.city_id = 8;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 62, 2, 1, NULL, NOW() FROM route r WHERE r.title = '重庆美食2日游' AND r.city_id = 8;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 60, 1, 1, NULL, NOW() FROM route r WHERE r.title = '重庆自然3日游' AND r.city_id = 8;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 13, 2, 1, NULL, NOW() FROM route r WHERE r.title = '重庆自然3日游' AND r.city_id = 8;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 64, 2, 2, NULL, NOW() FROM route r WHERE r.title = '重庆自然3日游' AND r.city_id = 8;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 63, 2, 3, NULL, NOW() FROM route r WHERE r.title = '重庆自然3日游' AND r.city_id = 8;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 61, 2, 4, NULL, NOW() FROM route r WHERE r.title = '重庆自然3日游' AND r.city_id = 8;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 62, 3, 1, NULL, NOW() FROM route r WHERE r.title = '重庆自然3日游' AND r.city_id = 8;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 65, 1, 1, NULL, NOW() FROM route r WHERE r.title = '苏州水乡3日游' AND r.city_id = 9;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 66, 1, 2, NULL, NOW() FROM route r WHERE r.title = '苏州水乡3日游' AND r.city_id = 9;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 69, 2, 1, NULL, NOW() FROM route r WHERE r.title = '苏州水乡3日游' AND r.city_id = 9;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 14, 2, 2, NULL, NOW() FROM route r WHERE r.title = '苏州水乡3日游' AND r.city_id = 9;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 67, 2, 3, NULL, NOW() FROM route r WHERE r.title = '苏州水乡3日游' AND r.city_id = 9;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 68, 3, 1, NULL, NOW() FROM route r WHERE r.title = '苏州水乡3日游' AND r.city_id = 9;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 69, 1, 1, NULL, NOW() FROM route r WHERE r.title = '苏州古城1日游' AND r.city_id = 9;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 14, 1, 2, NULL, NOW() FROM route r WHERE r.title = '苏州古城1日游' AND r.city_id = 9;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 70, 1, 1, NULL, NOW() FROM route r WHERE r.title = '南京亲子3日游' AND r.city_id = 10;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 73, 1, 2, NULL, NOW() FROM route r WHERE r.title = '南京亲子3日游' AND r.city_id = 10;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 74, 2, 1, NULL, NOW() FROM route r WHERE r.title = '南京亲子3日游' AND r.city_id = 10;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 71, 3, 1, NULL, NOW() FROM route r WHERE r.title = '南京亲子3日游' AND r.city_id = 10;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 72, 3, 2, NULL, NOW() FROM route r WHERE r.title = '南京亲子3日游' AND r.city_id = 10;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 15, 3, 3, NULL, NOW() FROM route r WHERE r.title = '南京亲子3日游' AND r.city_id = 10;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 70, 1, 1, NULL, NOW() FROM route r WHERE r.title = '南京秋色2日游' AND r.city_id = 10;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 71, 2, 1, NULL, NOW() FROM route r WHERE r.title = '南京秋色2日游' AND r.city_id = 10;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 72, 2, 2, NULL, NOW() FROM route r WHERE r.title = '南京秋色2日游' AND r.city_id = 10;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 15, 2, 3, NULL, NOW() FROM route r WHERE r.title = '南京秋色2日游' AND r.city_id = 10;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 16, 1, 1, NULL, NOW() FROM route r WHERE r.title = '武汉美食2日游' AND r.city_id = 11;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 79, 2, 1, NULL, NOW() FROM route r WHERE r.title = '武汉美食2日游' AND r.city_id = 11;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 77, 2, 2, NULL, NOW() FROM route r WHERE r.title = '武汉美食2日游' AND r.city_id = 11;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 76, 2, 3, NULL, NOW() FROM route r WHERE r.title = '武汉美食2日游' AND r.city_id = 11;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 16, 1, 1, NULL, NOW() FROM route r WHERE r.title = '武汉湖光2日游' AND r.city_id = 11;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 79, 2, 1, NULL, NOW() FROM route r WHERE r.title = '武汉湖光2日游' AND r.city_id = 11;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 77, 2, 2, NULL, NOW() FROM route r WHERE r.title = '武汉湖光2日游' AND r.city_id = 11;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 76, 2, 3, NULL, NOW() FROM route r WHERE r.title = '武汉湖光2日游' AND r.city_id = 11;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 17, 1, 1, NULL, NOW() FROM route r WHERE r.title = '长沙亲子3日游' AND r.city_id = 12;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 83, 2, 1, NULL, NOW() FROM route r WHERE r.title = '长沙亲子3日游' AND r.city_id = 12;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 82, 2, 2, NULL, NOW() FROM route r WHERE r.title = '长沙亲子3日游' AND r.city_id = 12;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 85, 2, 3, NULL, NOW() FROM route r WHERE r.title = '长沙亲子3日游' AND r.city_id = 12;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 81, 2, 4, NULL, NOW() FROM route r WHERE r.title = '长沙亲子3日游' AND r.city_id = 12;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 84, 3, 1, NULL, NOW() FROM route r WHERE r.title = '长沙亲子3日游' AND r.city_id = 12;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 17, 1, 1, NULL, NOW() FROM route r WHERE r.title = '长沙人文2日游' AND r.city_id = 12;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 81, 1, 2, NULL, NOW() FROM route r WHERE r.title = '长沙人文2日游' AND r.city_id = 12;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 83, 2, 1, NULL, NOW() FROM route r WHERE r.title = '长沙人文2日游' AND r.city_id = 12;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 82, 2, 2, NULL, NOW() FROM route r WHERE r.title = '长沙人文2日游' AND r.city_id = 12;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 18, 1, 1, NULL, NOW() FROM route r WHERE r.title = '厦门亲子3日游' AND r.city_id = 13;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 86, 2, 1, NULL, NOW() FROM route r WHERE r.title = '厦门亲子3日游' AND r.city_id = 13;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 87, 2, 2, NULL, NOW() FROM route r WHERE r.title = '厦门亲子3日游' AND r.city_id = 13;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 90, 2, 3, NULL, NOW() FROM route r WHERE r.title = '厦门亲子3日游' AND r.city_id = 13;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 89, 3, 1, NULL, NOW() FROM route r WHERE r.title = '厦门亲子3日游' AND r.city_id = 13;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 88, 3, 2, NULL, NOW() FROM route r WHERE r.title = '厦门亲子3日游' AND r.city_id = 13;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 18, 1, 1, NULL, NOW() FROM route r WHERE r.title = '厦门环岛1日游' AND r.city_id = 13;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 86, 1, 2, NULL, NOW() FROM route r WHERE r.title = '厦门环岛1日游' AND r.city_id = 13;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 92, 1, 1, NULL, NOW() FROM route r WHERE r.title = '青岛亲子2日游' AND r.city_id = 14;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 93, 1, 2, NULL, NOW() FROM route r WHERE r.title = '青岛亲子2日游' AND r.city_id = 14;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 91, 1, 3, NULL, NOW() FROM route r WHERE r.title = '青岛亲子2日游' AND r.city_id = 14;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 19, 2, 1, NULL, NOW() FROM route r WHERE r.title = '青岛亲子2日游' AND r.city_id = 14;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 95, 1, 1, NULL, NOW() FROM route r WHERE r.title = '青岛山海3日游' AND r.city_id = 14;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 92, 2, 1, NULL, NOW() FROM route r WHERE r.title = '青岛山海3日游' AND r.city_id = 14;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 93, 2, 2, NULL, NOW() FROM route r WHERE r.title = '青岛山海3日游' AND r.city_id = 14;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 94, 2, 3, NULL, NOW() FROM route r WHERE r.title = '青岛山海3日游' AND r.city_id = 14;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 91, 2, 4, NULL, NOW() FROM route r WHERE r.title = '青岛山海3日游' AND r.city_id = 14;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 19, 3, 1, NULL, NOW() FROM route r WHERE r.title = '青岛山海3日游' AND r.city_id = 14;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 98, 1, 1, NULL, NOW() FROM route r WHERE r.title = '昆明民族3日游' AND r.city_id = 15;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 97, 1, 2, NULL, NOW() FROM route r WHERE r.title = '昆明民族3日游' AND r.city_id = 15;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 96, 1, 3, NULL, NOW() FROM route r WHERE r.title = '昆明民族3日游' AND r.city_id = 15;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 99, 2, 1, NULL, NOW() FROM route r WHERE r.title = '昆明民族3日游' AND r.city_id = 15;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 100, 2, 2, NULL, NOW() FROM route r WHERE r.title = '昆明民族3日游' AND r.city_id = 15;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 20, 3, 1, NULL, NOW() FROM route r WHERE r.title = '昆明民族3日游' AND r.city_id = 15;

INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 98, 1, 1, NULL, NOW() FROM route r WHERE r.title = '昆明自然2日游' AND r.city_id = 15;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 99, 1, 2, NULL, NOW() FROM route r WHERE r.title = '昆明自然2日游' AND r.city_id = 15;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 96, 1, 3, NULL, NOW() FROM route r WHERE r.title = '昆明自然2日游' AND r.city_id = 15;
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes, created_at)
SELECT r.id, 20, 2, 1, NULL, NOW() FROM route r WHERE r.title = '昆明自然2日游' AND r.city_id = 15;

