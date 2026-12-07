-- 各城市景点 + 景点点评种子数据（演示用）
-- 由 scripts/gen_attraction_seed.py 生成
-- 名称/地址/票价/开放时间按公开常识填写；点评为演示文案

SET NAMES utf8mb4;

-- ---------- 北京 (city_id=1) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '颐和园', 1, '北京市海淀区新建宫门路19号', '清代皇家园林，昆明湖与万寿山构成经典山水格局', 30.00, '6:30-18:00', 39.999982, 116.275497, '["https://picsum.photos/seed/attr-1-0a/800/500","https://picsum.photos/seed/attr-1-0b/800/500"]', 4.8, 98200) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 1 AND name = '颐和园');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '天安门广场', 1, '北京市东城区东长安街', '世界最大的城市广场，看升旗要提前查时间', 0.00, '5:00-22:00', 39.905500, 116.397700, '["https://picsum.photos/seed/attr-1-1a/800/500","https://picsum.photos/seed/attr-1-1b/800/500"]', 4.7, 156000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 1 AND name = '天安门广场');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '圆明园遗址公园', 1, '北京市海淀区清华西路28号', '西洋楼残柱是近代史最直观的一课', 10.00, '7:00-19:30', 40.008200, 116.298000, '["https://picsum.photos/seed/attr-1-2a/800/500","https://picsum.photos/seed/attr-1-2b/800/500"]', 4.6, 62400) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 1 AND name = '圆明园遗址公园');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '什刹海', 1, '北京市西城区羊房胡同', '前海后海连成一片，胡同与酒吧混杂的老城肌理', 0.00, '全天开放', 39.940100, 116.386900, '["https://picsum.photos/seed/attr-1-3a/800/500","https://picsum.photos/seed/attr-1-3b/800/500"]', 4.5, 71300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 1 AND name = '什刹海');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '雍和宫', 1, '北京市东城区雍和宫大街12号', '北京规模最大的藏传佛教寺院，香火极旺', 25.00, '9:00-16:00', 39.947000, 116.417000, '["https://picsum.photos/seed/attr-1-4a/800/500","https://picsum.photos/seed/attr-1-4b/800/500"]', 4.7, 58900) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 1 AND name = '雍和宫');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '慕田峪长城', 1, '北京市怀柔区渤海镇慕田峪村', '比八达岭人少，植被覆盖率高，适合慢走', 45.00, '7:30-17:30', 40.431900, 116.570100, '["https://picsum.photos/seed/attr-1-5a/800/500","https://picsum.photos/seed/attr-1-5b/800/500"]', 4.8, 83200) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 1 AND name = '慕田峪长城');

-- ---------- 上海 (city_id=2) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '东方明珠广播电视塔', 2, '上海市浦东新区世纪大道1号', '陆家嘴地标，259米观光层可俯瞰外滩全景', 199.00, '8:30-21:30', 31.239700, 121.499800, '["https://picsum.photos/seed/attr-2-0a/800/500","https://picsum.photos/seed/attr-2-0b/800/500"]', 4.6, 134000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 2 AND name = '东方明珠广播电视塔');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '豫园', 2, '上海市黄浦区福佑路168号', '明代江南园林，紧邻城隍庙小吃街', 40.00, '8:45-16:45', 31.227200, 121.492500, '["https://picsum.photos/seed/attr-2-1a/800/500","https://picsum.photos/seed/attr-2-1b/800/500"]', 4.4, 87600) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 2 AND name = '豫园');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '上海博物馆', 2, '上海市黄浦区人民大道201号', '青铜器与陶瓷馆是镇馆强项，免费但要预约', 0.00, '9:00-17:00（周一闭馆）', 31.228600, 121.475400, '["https://picsum.photos/seed/attr-2-2a/800/500","https://picsum.photos/seed/attr-2-2b/800/500"]', 4.8, 71200) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 2 AND name = '上海博物馆');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '田子坊', 2, '上海市黄浦区泰康路210弄', '石库门弄堂改造的创意街区，适合傍晚逛', 0.00, '全天开放', 31.208100, 121.469300, '["https://picsum.photos/seed/attr-2-3a/800/500","https://picsum.photos/seed/attr-2-3b/800/500"]', 4.2, 64300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 2 AND name = '田子坊');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '武康路', 2, '上海市徐汇区武康路', '梧桐树下的老洋房街区，秋天最好看', 0.00, '全天开放', 31.204800, 121.437200, '["https://picsum.photos/seed/attr-2-4a/800/500","https://picsum.photos/seed/attr-2-4b/800/500"]', 4.6, 92800) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 2 AND name = '武康路');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '上海科技馆', 2, '上海市浦东新区世纪大道2000号', '亲子首选，机器人世界与地壳探秘展区人气高', 45.00, '9:00-17:15（周一闭馆）', 31.217900, 121.541800, '["https://picsum.photos/seed/attr-2-5a/800/500","https://picsum.photos/seed/attr-2-5b/800/500"]', 4.5, 55100) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 2 AND name = '上海科技馆');

-- ---------- 广州 (city_id=3) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '沙面岛', 3, '广州市荔湾区沙面大街', '欧陆风情建筑群，适合散步拍照', 0.00, '全天开放', 23.106600, 113.242600, '["https://picsum.photos/seed/attr-3-0a/800/500","https://picsum.photos/seed/attr-3-0b/800/500"]', 4.5, 68200) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 3 AND name = '沙面岛');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '陈家祠', 3, '广州市荔湾区中山七路恩龙里34号', '岭南建筑装饰工艺集大成，木雕砖雕值得细看', 10.00, '8:30-17:30', 23.129000, 113.243500, '["https://picsum.photos/seed/attr-3-1a/800/500","https://picsum.photos/seed/attr-3-1b/800/500"]', 4.7, 59400) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 3 AND name = '陈家祠');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '白云山', 3, '广州市白云区广园中路801号', '市区内的天然氧吧，摩星岭可俯瞰全城', 5.00, '6:00-21:00', 23.183300, 113.296100, '["https://picsum.photos/seed/attr-3-2a/800/500","https://picsum.photos/seed/attr-3-2b/800/500"]', 4.6, 76300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 3 AND name = '白云山');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '越秀公园', 3, '广州市越秀区解放北路988号', '五羊石像与镇海楼都在园内，适合半日游', 0.00, '6:00-21:30', 23.137200, 113.262800, '["https://picsum.photos/seed/attr-3-3a/800/500","https://picsum.photos/seed/attr-3-3b/800/500"]', 4.4, 51800) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 3 AND name = '越秀公园');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '上下九步行街', 3, '广州市荔湾区上下九路', '骑楼老街，小吃和百货混在一起', 0.00, '全天开放', 23.118900, 113.246800, '["https://picsum.photos/seed/attr-3-4a/800/500","https://picsum.photos/seed/attr-3-4b/800/500"]', 4.2, 62700) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 3 AND name = '上下九步行街');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '长隆野生动物世界', 3, '广州市番禺区迎宾路', '国内规模靠前的野生动物园，建议留一整天', 250.00, '9:30-18:00', 23.004200, 113.323600, '["https://picsum.photos/seed/attr-3-5a/800/500","https://picsum.photos/seed/attr-3-5b/800/500"]', 4.7, 118000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 3 AND name = '长隆野生动物世界');

-- ---------- 深圳 (city_id=4) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '世界之窗', 4, '深圳市南山区深南大道9037号', '微缩景观主题公园，适合带孩子', 220.00, '9:00-21:30', 22.539500, 113.973900, '["https://picsum.photos/seed/attr-4-0a/800/500","https://picsum.photos/seed/attr-4-0b/800/500"]', 4.3, 89700) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 4 AND name = '世界之窗');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '深圳湾公园', 4, '深圳市南山区滨海大道', '15公里海岸线，骑行和看日落的好去处', 0.00, '全天开放', 22.508400, 113.938900, '["https://picsum.photos/seed/attr-4-1a/800/500","https://picsum.photos/seed/attr-4-1b/800/500"]', 4.6, 105000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 4 AND name = '深圳湾公园');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '华侨城创意文化园', 4, '深圳市南山区恩平街', '旧厂房改造的艺术区，展览和小店密集', 0.00, '全天开放', 22.545300, 113.989200, '["https://picsum.photos/seed/attr-4-2a/800/500","https://picsum.photos/seed/attr-4-2b/800/500"]', 4.4, 47100) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 4 AND name = '华侨城创意文化园');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '大鹏所城', 4, '深圳市龙岗区大鹏街道鹏城村', '明清海防军事城堡，深圳简称鹏城的由来', 20.00, '8:30-17:30', 22.597200, 114.463800, '["https://picsum.photos/seed/attr-4-3a/800/500","https://picsum.photos/seed/attr-4-3b/800/500"]', 4.5, 38600) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 4 AND name = '大鹏所城');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '莲花山公园', 4, '深圳市福田区红荔路6030号', '山顶广场看市民中心与平安大厦天际线', 0.00, '6:00-23:00', 22.556000, 114.057300, '["https://picsum.photos/seed/attr-4-4a/800/500","https://picsum.photos/seed/attr-4-4b/800/500"]', 4.6, 73400) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 4 AND name = '莲花山公园');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '东部华侨城', 4, '深圳市盐田区大梅沙', '山海之间的度假区，茶溪谷与大侠谷分开售票', 280.00, '9:00-18:00', 22.617100, 114.304900, '["https://picsum.photos/seed/attr-4-5a/800/500","https://picsum.photos/seed/attr-4-5b/800/500"]', 4.2, 52300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 4 AND name = '东部华侨城');

-- ---------- 成都 (city_id=5) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '成都大熊猫繁育研究基地', 5, '成都市成华区熊猫大道1375号', '早上8点前到，熊猫最活跃的时候', 55.00, '7:30-18:00', 30.732700, 104.146700, '["https://picsum.photos/seed/attr-5-0a/800/500","https://picsum.photos/seed/attr-5-0b/800/500"]', 4.8, 172000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 5 AND name = '成都大熊猫繁育研究基地');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '武侯祠', 5, '成都市武侯区武侯祠大街231号', '三国文化核心，与锦里一墙之隔', 50.00, '8:00-20:00', 30.646900, 104.045900, '["https://picsum.photos/seed/attr-5-1a/800/500","https://picsum.photos/seed/attr-5-1b/800/500"]', 4.6, 84300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 5 AND name = '武侯祠');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '锦里古街', 5, '成都市武侯区武侯祠大街231号附1号', '仿古商业街，小吃集中但人多', 0.00, '全天开放', 30.645800, 104.047000, '["https://picsum.photos/seed/attr-5-2a/800/500","https://picsum.photos/seed/attr-5-2b/800/500"]', 4.4, 112000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 5 AND name = '锦里古街');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '杜甫草堂', 5, '成都市青羊区青华路37号', '诗圣故居，园林比想象中清幽', 50.00, '8:00-19:00', 30.660000, 104.028500, '["https://picsum.photos/seed/attr-5-3a/800/500","https://picsum.photos/seed/attr-5-3b/800/500"]', 4.6, 59700) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 5 AND name = '杜甫草堂');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '青城山', 5, '成都市都江堰市青城山镇', '道教名山，前山宗教建筑、后山自然风光', 90.00, '8:00-17:00', 30.902700, 103.568300, '["https://picsum.photos/seed/attr-5-4a/800/500","https://picsum.photos/seed/attr-5-4b/800/500"]', 4.7, 88200) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 5 AND name = '青城山');

-- ---------- 西安 (city_id=6) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '西安城墙', 6, '西安市碑林区南大街2号', '完整保存的明城墙，骑车绕一圈约2小时', 54.00, '8:00-22:00', 34.259500, 108.942100, '["https://picsum.photos/seed/attr-6-0a/800/500","https://picsum.photos/seed/attr-6-0b/800/500"]', 4.7, 93600) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 6 AND name = '西安城墙');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '华清宫', 6, '西安市临潼区华清路38号', '唐代皇家温泉，晚上的长恨歌演出值得看', 120.00, '7:00-18:00', 34.363900, 109.215600, '["https://picsum.photos/seed/attr-6-1a/800/500","https://picsum.photos/seed/attr-6-1b/800/500"]', 4.5, 67400) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 6 AND name = '华清宫');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '陕西历史博物馆', 6, '西安市雁塔区小寨东路91号', '国宝级文物密度极高，必须提前预约', 0.00, '8:30-18:00（周一闭馆）', 34.222300, 108.951800, '["https://picsum.photos/seed/attr-6-2a/800/500","https://picsum.photos/seed/attr-6-2b/800/500"]', 4.9, 128000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 6 AND name = '陕西历史博物馆');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '回民街', 6, '西安市莲湖区北院门', '吃比逛更重要，认得门脸再进店', 0.00, '全天开放', 34.266700, 108.939400, '["https://picsum.photos/seed/attr-6-3a/800/500","https://picsum.photos/seed/attr-6-3b/800/500"]', 4.2, 143000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 6 AND name = '回民街');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '大唐不夜城', 6, '西安市雁塔区慈恩路', '夜游首选，不倒翁小姐姐和不夜城灯光是看点', 0.00, '全天开放', 34.216700, 108.964200, '["https://picsum.photos/seed/attr-6-4a/800/500","https://picsum.photos/seed/attr-6-4b/800/500"]', 4.6, 156000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 6 AND name = '大唐不夜城');

-- ---------- 杭州 (city_id=7) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '千岛湖', 7, '杭州市淳安县千岛湖镇', '人工湖形成的水上迷宫，适合两天一夜', 130.00, '8:00-16:30', 29.605100, 119.042000, '["https://picsum.photos/seed/attr-7-0a/800/500","https://picsum.photos/seed/attr-7-0b/800/500"]', 4.7, 74200) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 7 AND name = '千岛湖');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '西溪国家湿地公园', 7, '杭州市西湖区天目山路518号', '城市里的湿地，摇橹船是正确打开方式', 80.00, '7:30-17:30', 30.264900, 120.070700, '["https://picsum.photos/seed/attr-7-1a/800/500","https://picsum.photos/seed/attr-7-1b/800/500"]', 4.5, 61800) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 7 AND name = '西溪国家湿地公园');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '京杭大运河(杭州段)', 7, '杭州市拱墅区运河广场', '夜游运河看拱宸桥，比白天有味道', 0.00, '全天开放', 30.319800, 120.143900, '["https://picsum.photos/seed/attr-7-2a/800/500","https://picsum.photos/seed/attr-7-2b/800/500"]', 4.4, 38900) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 7 AND name = '京杭大运河(杭州段)');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '雷峰塔', 7, '杭州市西湖区南山路15号', '登塔看西湖全景，黄昏时分最好', 40.00, '8:00-20:00', 30.231500, 120.148900, '["https://picsum.photos/seed/attr-7-3a/800/500","https://picsum.photos/seed/attr-7-3b/800/500"]', 4.4, 82600) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 7 AND name = '雷峰塔');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '宋城', 7, '杭州市西湖区之江路148号', '宋城千古情演出是核心，单买景区含演出', 320.00, '9:00-21:00', 30.172000, 120.092300, '["https://picsum.photos/seed/attr-7-4a/800/500","https://picsum.photos/seed/attr-7-4b/800/500"]', 4.5, 95700) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 7 AND name = '宋城');

-- ---------- 重庆 (city_id=8) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '磁器口古镇', 8, '重庆市沙坪坝区磁器口正街', '老码头古镇，麻花和陈麻花是两回事', 0.00, '全天开放', 29.577200, 106.449800, '["https://picsum.photos/seed/attr-8-0a/800/500","https://picsum.photos/seed/attr-8-0b/800/500"]', 4.4, 98300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 8 AND name = '磁器口古镇');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '长江索道', 8, '重庆市渝中区新华路151号', '横跨长江的空中巴士，排队时间要留够', 30.00, '7:00-22:00', 29.558300, 106.580300, '["https://picsum.photos/seed/attr-8-1a/800/500","https://picsum.photos/seed/attr-8-1b/800/500"]', 4.5, 112000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 8 AND name = '长江索道');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '武隆天生三桥', 8, '重庆市武隆区仙女山镇', '喀斯特天生桥群，变形金刚取景地', 95.00, '8:30-16:30', 29.453100, 107.802400, '["https://picsum.photos/seed/attr-8-2a/800/500","https://picsum.photos/seed/attr-8-2b/800/500"]', 4.8, 76800) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 8 AND name = '武隆天生三桥');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '李子坝轻轨站', 8, '重庆市渝中区李子坝正街', '轻轨穿楼的最佳机位在对面观景平台', 0.00, '全天开放', 29.554000, 106.531200, '["https://picsum.photos/seed/attr-8-3a/800/500","https://picsum.photos/seed/attr-8-3b/800/500"]', 4.3, 134000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 8 AND name = '李子坝轻轨站');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '鹅岭二厂', 8, '重庆市渝中区鹅岭正街1号', '旧印刷厂改造文创园，天台看两江', 0.00, '全天开放', 29.551600, 106.525400, '["https://picsum.photos/seed/attr-8-4a/800/500","https://picsum.photos/seed/attr-8-4b/800/500"]', 4.4, 45200) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 8 AND name = '鹅岭二厂');

-- ---------- 苏州 (city_id=9) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '留园', 9, '苏州市姑苏区留园路338号', '中国四大名园之一，建筑空间处理精巧', 55.00, '7:30-17:00', 31.322200, 120.588900, '["https://picsum.photos/seed/attr-9-0a/800/500","https://picsum.photos/seed/attr-9-0b/800/500"]', 4.7, 59600) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 9 AND name = '留园');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '虎丘', 9, '苏州市姑苏区虎丘山门内8号', '吴中第一名胜，斜塔是标志', 70.00, '7:30-17:30', 31.336800, 120.574800, '["https://picsum.photos/seed/attr-9-1a/800/500","https://picsum.photos/seed/attr-9-1b/800/500"]', 4.5, 62400) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 9 AND name = '虎丘');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '平江路历史街区', 9, '苏州市姑苏区平江路', '沿河老街，适合慢慢走和小坐', 0.00, '全天开放', 31.314700, 120.626800, '["https://picsum.photos/seed/attr-9-2a/800/500","https://picsum.photos/seed/attr-9-2b/800/500"]', 4.6, 87300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 9 AND name = '平江路历史街区');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '同里古镇', 9, '苏州市吴江区同里镇', '水乡古镇里商业化程度较低的一个', 100.00, '7:30-17:15', 31.155800, 120.716100, '["https://picsum.photos/seed/attr-9-3a/800/500","https://picsum.photos/seed/attr-9-3b/800/500"]', 4.5, 48100) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 9 AND name = '同里古镇');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '苏州博物馆', 9, '苏州市姑苏区东北街204号', '贝聿铭设计，建筑本身比展品更吸引人', 0.00, '9:00-17:00（周一闭馆）', 31.324100, 120.629000, '["https://picsum.photos/seed/attr-9-4a/800/500","https://picsum.photos/seed/attr-9-4b/800/500"]', 4.9, 96400) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 9 AND name = '苏州博物馆');

-- ---------- 南京 (city_id=10) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '夫子庙-秦淮河', 10, '南京市秦淮区贡院街', '夜游秦淮河是南京标配，画舫从夫子庙码头出发', 0.00, '全天开放', 32.020600, 118.787000, '["https://picsum.photos/seed/attr-10-0a/800/500","https://picsum.photos/seed/attr-10-0b/800/500"]', 4.6, 118000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 10 AND name = '夫子庙-秦淮河');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '南京博物院', 10, '南京市玄武区中山东路321号', '民国馆复刻街景，值得留三小时', 0.00, '9:00-17:00（周一闭馆）', 32.043200, 118.823100, '["https://picsum.photos/seed/attr-10-1a/800/500","https://picsum.photos/seed/attr-10-1b/800/500"]', 4.9, 107000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 10 AND name = '南京博物院');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '明孝陵', 10, '南京市玄武区紫金山南麓独龙阜', '朱元璋陵寝，神道的秋天最好看', 70.00, '6:30-18:00', 32.058400, 118.834000, '["https://picsum.photos/seed/attr-10-2a/800/500","https://picsum.photos/seed/attr-10-2b/800/500"]', 4.7, 68900) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 10 AND name = '明孝陵');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '总统府', 10, '南京市玄武区长江路292号', '从太平天国到民国的近代史现场', 35.00, '8:30-18:00', 32.045200, 118.790200, '["https://picsum.photos/seed/attr-10-3a/800/500","https://picsum.photos/seed/attr-10-3b/800/500"]', 4.6, 72400) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 10 AND name = '总统府');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '玄武湖公园', 10, '南京市玄武区玄武巷1号', '城墙内的城市湖泊，环湖一圈约10公里', 0.00, '6:00-22:00', 32.074900, 118.795200, '["https://picsum.photos/seed/attr-10-4a/800/500","https://picsum.photos/seed/attr-10-4b/800/500"]', 4.6, 81500) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 10 AND name = '玄武湖公园');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '雨花台风景区', 10, '南京市雨花台区雨花路215号', '革命纪念地兼园林，雨花石是特产', 0.00, '6:00-18:00', 31.997900, 118.781700, '["https://picsum.photos/seed/attr-10-5a/800/500","https://picsum.photos/seed/attr-10-5b/800/500"]', 4.5, 46300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 10 AND name = '雨花台风景区');

-- ---------- 武汉 (city_id=11) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '东湖', 11, '武汉市武昌区沿湖大道16号', '中国最大的城中湖，绿道骑车很舒服', 0.00, '全天开放', 30.556800, 114.410600, '["https://picsum.photos/seed/attr-11-0a/800/500","https://picsum.photos/seed/attr-11-0b/800/500"]', 4.6, 89200) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 11 AND name = '东湖');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '武汉大学', 11, '武汉市武昌区珞珈山街道八一路299号', '樱花季需预约，老斋舍是建筑精华', 0.00, '8:00-18:00', 30.538000, 114.361600, '["https://picsum.photos/seed/attr-11-1a/800/500","https://picsum.photos/seed/attr-11-1b/800/500"]', 4.7, 123000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 11 AND name = '武汉大学');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '户部巷', 11, '武汉市武昌区户部巷', '过早一条街，热干面豆皮汤包全都有', 0.00, '全天开放', 30.547900, 114.305400, '["https://picsum.photos/seed/attr-11-2a/800/500","https://picsum.photos/seed/attr-11-2b/800/500"]', 4.2, 96700) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 11 AND name = '户部巷');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '湖北省博物馆', 11, '武汉市武昌区东湖路160号', '越王勾践剑和曾侯乙编钟在此', 0.00, '9:00-17:00（周一闭馆）', 30.562500, 114.371600, '["https://picsum.photos/seed/attr-11-3a/800/500","https://picsum.photos/seed/attr-11-3b/800/500"]', 4.8, 78400) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 11 AND name = '湖北省博物馆');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '汉口江滩', 11, '武汉市江岸区沿江大道', '长江边的城市公园，夜景开阔', 0.00, '全天开放', 30.592100, 114.298700, '["https://picsum.photos/seed/attr-11-4a/800/500","https://picsum.photos/seed/attr-11-4b/800/500"]', 4.5, 61200) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 11 AND name = '汉口江滩');

-- ---------- 长沙 (city_id=12) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '橘子洲头', 12, '长沙市岳麓区橘子洲头2号', '青年毛泽东雕像与湘江风光带', 0.00, '全天开放', 28.194100, 112.961000, '["https://picsum.photos/seed/attr-12-0a/800/500","https://picsum.photos/seed/attr-12-0b/800/500"]', 4.6, 105000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 12 AND name = '橘子洲头');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '太平老街', 12, '长沙市天心区太平街', '保留最完整的老街，小吃密集', 0.00, '全天开放', 28.195800, 112.972400, '["https://picsum.photos/seed/attr-12-1a/800/500","https://picsum.photos/seed/attr-12-1b/800/500"]', 4.3, 87600) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 12 AND name = '太平老街');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '湖南省博物馆', 12, '长沙市开福区东风路50号', '马王堆汉墓陈列是绝对主角', 0.00, '9:00-17:00（周一闭馆）', 28.214600, 112.993400, '["https://picsum.photos/seed/attr-12-2a/800/500","https://picsum.photos/seed/attr-12-2b/800/500"]', 4.8, 92300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 12 AND name = '湖南省博物馆');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '长沙世界之窗', 12, '长沙市开福区三一大道485号', '游乐项目多，适合带小朋友', 200.00, '9:00-21:00', 28.227600, 113.033800, '["https://picsum.photos/seed/attr-12-3a/800/500","https://picsum.photos/seed/attr-12-3b/800/500"]', 4.2, 45600) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 12 AND name = '长沙世界之窗');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '超级文和友', 12, '长沙市天心区湘江中路二段36号', '复刻老长沙的商业场景，排队更值得体验', 0.00, '11:00-次日2:00', 28.193800, 112.966800, '["https://picsum.photos/seed/attr-12-4a/800/500","https://picsum.photos/seed/attr-12-4b/800/500"]', 4.3, 78200) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 12 AND name = '超级文和友');

-- ---------- 厦门 (city_id=13) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '厦门大学', 13, '厦门市思明区思明南路422号', '中国最美校园之一，进校要提前预约', 0.00, '12:00-14:00,17:00后', 24.436700, 118.096800, '["https://picsum.photos/seed/attr-13-0a/800/500","https://picsum.photos/seed/attr-13-0b/800/500"]', 4.7, 118000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 13 AND name = '厦门大学');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '南普陀寺', 13, '厦门市思明区思明南路515号', '闽南佛教名刹，素饼是必买', 0.00, '4:00-18:00', 24.442100, 118.098700, '["https://picsum.photos/seed/attr-13-1a/800/500","https://picsum.photos/seed/attr-13-1b/800/500"]', 4.6, 76300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 13 AND name = '南普陀寺');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '曾厝垵', 13, '厦门市思明区曾厝垵社', '文艺渔村，民宿和小吃街混在一起', 0.00, '全天开放', 24.430200, 118.122000, '["https://picsum.photos/seed/attr-13-2a/800/500","https://picsum.photos/seed/attr-13-2b/800/500"]', 4.1, 95400) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 13 AND name = '曾厝垵');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '环岛路', 13, '厦门市思明区环岛路', '海边骑行道，看日出从会展中心出发', 0.00, '全天开放', 24.447300, 118.138900, '["https://picsum.photos/seed/attr-13-3a/800/500","https://picsum.photos/seed/attr-13-3b/800/500"]', 4.7, 89300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 13 AND name = '环岛路');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '胡里山炮台', 13, '厦门市思明区曾厝垵路2号', '克虏伯大炮是镇台之宝', 25.00, '7:30-18:00', 24.434900, 118.108700, '["https://picsum.photos/seed/attr-13-4a/800/500","https://picsum.photos/seed/attr-13-4b/800/500"]', 4.4, 38700) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 13 AND name = '胡里山炮台');

-- ---------- 青岛 (city_id=14) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '栈桥', 14, '青岛市市南区太平路12号', '青岛的标志，退潮时能走到回澜阁', 0.00, '全天开放', 36.060100, 120.320300, '["https://picsum.photos/seed/attr-14-0a/800/500","https://picsum.photos/seed/attr-14-0b/800/500"]', 4.5, 103000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 14 AND name = '栈桥');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '八大关', 14, '青岛市市南区八大关', '八条以关隘命名的路，各国建筑汇集', 0.00, '全天开放', 36.053700, 120.346900, '["https://picsum.photos/seed/attr-14-1a/800/500","https://picsum.photos/seed/attr-14-1b/800/500"]', 4.6, 81200) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 14 AND name = '八大关');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '青岛啤酒博物馆', 14, '青岛市市北区登州路56号', '原厂房改造，门票含两杯原浆', 60.00, '8:30-17:30', 36.072100, 120.360200, '["https://picsum.photos/seed/attr-14-2a/800/500","https://picsum.photos/seed/attr-14-2b/800/500"]', 4.6, 74500) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 14 AND name = '青岛啤酒博物馆');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '五四广场', 14, '青岛市市南区东海西路', '五月的风雕塑与浮山湾夜景', 0.00, '全天开放', 36.062900, 120.384500, '["https://picsum.photos/seed/attr-14-3a/800/500","https://picsum.photos/seed/attr-14-3b/800/500"]', 4.5, 66800) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 14 AND name = '五四广场');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '金沙滩', 14, '青岛市黄岛区金沙滩路', '沙质细软，夏天人多', 0.00, '全天开放', 35.964100, 120.212400, '["https://picsum.photos/seed/attr-14-4a/800/500","https://picsum.photos/seed/attr-14-4b/800/500"]', 4.4, 57300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 14 AND name = '金沙滩');

-- ---------- 昆明 (city_id=15) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '滇池', 15, '昆明市西山区滇池路', '冬天来喂海鸥，夏季看湖景', 0.00, '全天开放', 24.868700, 102.741200, '["https://picsum.photos/seed/attr-15-0a/800/500","https://picsum.photos/seed/attr-15-0b/800/500"]', 4.5, 78300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 15 AND name = '滇池');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '云南民族村', 15, '昆明市西山区滇池路1310号', '25个少数民族村寨浓缩在一处', 90.00, '8:30-18:00', 24.956800, 102.741900, '["https://picsum.photos/seed/attr-15-1a/800/500","https://picsum.photos/seed/attr-15-1b/800/500"]', 4.4, 49600) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 15 AND name = '云南民族村');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '西山龙门', 15, '昆明市西山区西山风景区', '悬崖石刻栈道，俯瞰滇池全景', 40.00, '8:00-17:00', 24.961200, 102.702300, '["https://picsum.photos/seed/attr-15-2a/800/500","https://picsum.photos/seed/attr-15-2b/800/500"]', 4.6, 52100) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 15 AND name = '西山龙门');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '翠湖公园', 15, '昆明市五华区翠湖南路67号', '城中湖，冬天红嘴鸥会过来', 0.00, '6:30-22:00', 25.048600, 102.712300, '["https://picsum.photos/seed/attr-15-3a/800/500","https://picsum.photos/seed/attr-15-3b/800/500"]', 4.5, 63400) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 15 AND name = '翠湖公园');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '金马碧鸡坊', 15, '昆明市五华区三市街与金碧路交叉口', '昆明老城地标，夜景比白天好看', 0.00, '全天开放', 25.038900, 102.713400, '["https://picsum.photos/seed/attr-15-4a/800/500","https://picsum.photos/seed/attr-15-4b/800/500"]', 4.2, 41800) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 15 AND name = '金马碧鸡坊');

-- ---------- 景点点评（给每个景点配 2-3 条） ----------

INSERT INTO attraction_review (attraction_id, user_id, rating, content)
SELECT a.id, u.uid, u.rating, u.content
FROM attraction a
JOIN (
  SELECT 1 AS uid, 5 AS rating, '整体体验超出预期，动线规划合理，建议早点去避开人流。' AS content
  UNION ALL SELECT 2, 5, '值得专程来一趟，细节做得很扎实，拍照也很出片。'
  UNION ALL SELECT 3, 4, '风景没得说，就是节假日人比较多，建议错峰。'
  UNION ALL SELECT 4, 4, '性价比不错，配套的餐饮和卫生间都比较方便。'
  UNION ALL SELECT 5, 5, '讲解牌写得认真，逛下来能学到不少东西。'
  UNION ALL SELECT 6, 4, '环境安静，适合慢慢走，两三个小时差不多。'
  UNION ALL SELECT 7, 4, '交通方便，地铁出来走几分钟就到，指示牌清楚。'
  UNION ALL SELECT 8, 5, '第二次来了，依然觉得值得，每次都有新发现。'
  UNION ALL SELECT 9, 3, '地方不错，但门票偏贵，商业化痕迹有点重。'
  UNION ALL SELECT 10, 4, '适合带孩子来，科普性做得比较好。'
) u ON (a.id + u.uid) % 5 = 0
WHERE NOT EXISTS (
  SELECT 1 FROM attraction_review r WHERE r.attraction_id = a.id AND r.user_id = u.uid
);

-- 景点合计 80 个（新增）
SELECT c.name AS city, COUNT(a.id) AS attractions FROM city c LEFT JOIN attraction a ON a.city_id = c.id GROUP BY c.id ORDER BY c.id;