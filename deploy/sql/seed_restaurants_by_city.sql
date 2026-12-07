-- 各城市餐厅种子数据（演示用）
-- 由 scripts/gen_restaurant_seed.py 生成，请勿手工修改
-- 名称取自各城市有代表性的餐厅；门牌号与电话为演示占位；坐标为城市中心附近的合理分布

SET NAMES utf8mb4;

-- ---------- 北京 (city_id=1) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '四季民福烤鸭店(故宫店)', 1, '东城区南池子大街11号', 39.912200, 116.402400, 4.8, 'medium', 160.00, '北京菜', '故宫角楼景观', '010-60001000', '10:30-22:00', NULL, '故宫东华门外的烤鸭名店，靠窗可望角楼') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 1 AND name = '四季民福烤鸭店(故宫店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '姚记炒肝店(鼓楼店)', 1, '东城区鼓楼东大街311号', 39.924200, 116.399400, 4.3, 'low', 30.00, '北京菜', '炒肝卤煮', '010-60371017', '6:30-21:00', NULL, '老北京早饭标配，炒肝配包子的地道吃法') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 1 AND name = '姚记炒肝店(鼓楼店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '紫光园(牛街店)', 1, '西城区牛街西里二区3号楼', 39.894200, 116.357400, 4.5, 'low', 60.00, '清真', '清真家常', '010-60741034', '6:00-21:30', NULL, '牛街清真老字号，糖火烧和酱牛肉必点') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 1 AND name = '紫光园(牛街店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '护国寺小吃(护国寺总店)', 1, '西城区护国寺大街93号', 39.914200, 116.377400, 4.2, 'low', 25.00, '小吃', '京味小吃', '010-61111051', '6:00-21:00', NULL, '豆汁焦圈豌豆黄，一次尝遍京味小食') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 1 AND name = '护国寺小吃(护国寺总店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '南锣肥猫烤鱼(南锣鼓巷店)', 1, '东城区南锣鼓巷115号', 39.922200, 116.404400, 4.4, 'medium', 90.00, '川菜', '烤鱼', '010-61481068', '11:00-次日1:00', NULL, '胡同里的深夜烤鱼，麻辣鲜香够味') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 1 AND name = '南锣肥猫烤鱼(南锣鼓巷店)');

-- ---------- 上海 (city_id=2) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '老正兴菜馆(福州路店)', 2, '黄浦区福州路556号', 31.230400, 121.476700, 4.5, 'medium', 140.00, '上海菜', '本帮浓油赤酱', '021-61851085', '11:00-14:00,17:00-21:00', NULL, '百年本帮老店，油爆虾和红烧肉是招牌') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 2 AND name = '老正兴菜馆(福州路店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '兰心餐厅', 2, '黄浦区进贤路130号', 31.225400, 121.463700, 4.4, 'low', 70.00, '上海菜', '弄堂本帮菜', '021-62221102', '11:00-14:00,17:00-21:00', NULL, '进贤路上的小馆子，红烧肉要排队') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 2 AND name = '兰心餐厅');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '小杨生煎(吴江路店)', 2, '静安区吴江路269号', 31.234400, 121.465700, 4.3, 'low', 30.00, '小吃', '生煎', '021-62591119', '7:00-21:30', NULL, '皮薄汁多的上海生煎代表') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 2 AND name = '小杨生煎(吴江路店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '人和馆(新天地店)', 2, '黄浦区马当路245号', 31.226400, 121.475700, 4.6, 'high', 220.00, '上海菜', '精致本帮', '021-62961136', '11:00-22:00', NULL, '把本帮菜做出精致感，适合带长辈') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 2 AND name = '人和馆(新天地店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT 'Seesaw Coffee(愚园路店)', 2, '静安区愚园路433号', 31.238400, 121.453700, 4.5, 'medium', 55.00, '咖啡', '精品咖啡', '021-63331153', '8:00-22:00', NULL, '老洋房里的精品咖啡，适合歇脚') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 2 AND name = 'Seesaw Coffee(愚园路店)');

-- ---------- 广州 (city_id=3) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '陶陶居(第十甫路总店)', 3, '荔湾区第十甫路20号', 23.123100, 113.244400, 4.6, 'medium', 110.00, '粤菜', '百年茶楼', '020-63701170', '7:00-22:00', NULL, '西关老茶楼，早茶点心一绝') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 3 AND name = '陶陶居(第十甫路总店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '炳胜品味(天河店)', 3, '天河区体育东路138号', 23.139100, 113.284400, 4.7, 'medium', 150.00, '粤菜', '顺德菜', '020-64071187', '11:00-14:30,17:00-22:00', NULL, '顺德菜代表，鱼生和烧鹅都稳') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 3 AND name = '炳胜品味(天河店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '银记肠粉店(文明路店)', 3, '越秀区文明路132号', 23.126100, 113.266400, 4.4, 'low', 25.00, '小吃', '布拉肠粉', '020-64441204', '6:30-21:00', NULL, '广州人从小吃到大的布拉肠粉') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 3 AND name = '银记肠粉店(文明路店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '大鸽饭(客村店)', 3, '海珠区新港中路356号', 23.099100, 113.279400, 4.5, 'medium', 90.00, '粤菜', '红烧乳鸽', '020-64811221', '11:00-22:00', NULL, '一只红烧乳鸽撑起一家店') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 3 AND name = '大鸽饭(客村店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '潮汕牛肉火锅(岗顶店)', 3, '天河区天河路598号', 23.143100, 113.288400, 4.6, 'medium', 120.00, '潮汕菜', '手打牛肉丸', '020-65181238', '11:00-次日2:00', NULL, '当天现宰黄牛肉，八秒涮熟') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 3 AND name = '潮汕牛肉火锅(岗顶店)');

-- ---------- 深圳 (city_id=4) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '潮乐园(福田店)', 4, '福田区福华三路168号', 22.543100, 114.062900, 4.5, 'medium', 130.00, '潮汕菜', '潮汕打冷', '0755-65551255', '11:00-22:00', NULL, '深圳潮汕菜的稳定选择，卤味出色') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 4 AND name = '潮乐园(福田店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '农耕记(车公庙店)', 4, '福田区泰然九路21号', 22.549100, 114.047900, 4.4, 'medium', 110.00, '湘菜', '湖南土菜', '0755-65921272', '11:00-22:00', NULL, '湖南土菜，剁椒鱼头份量实在') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 4 AND name = '农耕记(车公庙店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '八合里海记牛肉店(南山店)', 4, '南山区海德三道88号', 22.513100, 114.037900, 4.6, 'medium', 140.00, '潮汕菜', '鲜切牛肉', '0755-66291289', '11:00-次日1:00', NULL, '深圳排队王，吊龙和匙柄最抢手') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 4 AND name = '八合里海记牛肉店(南山店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '乐记海鲜(蛇口店)', 4, '南山区望海路1168号', 22.498100, 114.017900, 4.5, 'high', 260.00, '海鲜', '海鲜加工', '0755-66661306', '11:00-22:30', NULL, '靠海吃海，自选海鲜现加工') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 4 AND name = '乐记海鲜(蛇口店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '木屋烧烤(华强北店)', 4, '福田区华强北路1002号', 22.547100, 114.067900, 4.2, 'low', 70.00, '小吃', '烧烤', '0755-67031323', '17:00-次日3:00', NULL, '深圳人的深夜食堂，烤生蚝必点') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 4 AND name = '木屋烧烤(华强北店)');

-- ---------- 成都 (city_id=5) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '陈麻婆豆腐(青羊正街店)', 5, '青羊区青羊正街155号', 30.567800, 104.036800, 4.6, 'low', 60.00, '川菜', '麻婆豆腐', '028-67401340', '10:30-21:00', NULL, '麻婆豆腐的发源老店，麻辣烫香酥嫩') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 5 AND name = '陈麻婆豆腐(青羊正街店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '马旺子川小馆(宽窄巷子店)', 5, '青羊区长顺上街127号', 30.572800, 104.046800, 4.5, 'medium', 110.00, '川菜', '新派川菜', '028-67771357', '11:00-21:30', NULL, '把家常川菜做精细，人均不高') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 5 AND name = '马旺子川小馆(宽窄巷子店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '巴蜀大将火锅(春熙路店)', 5, '锦江区暑袜北二街45号', 30.580800, 104.064800, 4.6, 'medium', 120.00, '火锅', '牛油锅底', '028-68141374', '11:00-次日3:00', NULL, '牛油锅底醇厚，毛肚鸭肠新鲜') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 5 AND name = '巴蜀大将火锅(春熙路店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '甘记肥肠粉(总店)', 5, '锦江区东大街下东大街段', 30.576800, 104.072800, 4.4, 'low', 20.00, '小吃', '肥肠粉', '028-68511391', '7:00-21:00', NULL, '一碗肥肠粉配锅盔，成都早饭标准配置') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 5 AND name = '甘记肥肠粉(总店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '麻辣空间(天府三街店)', 5, '高新区天府三街69号', 30.512800, 104.096800, 4.5, 'medium', 130.00, '火锅', '清油锅底', '028-68881408', '11:00-次日2:00', NULL, '清油锅底不上火，适合怕辣的朋友') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 5 AND name = '麻辣空间(天府三街店)');

-- ---------- 西安 (city_id=6) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '西安饭庄(东大街店)', 6, '碑林区东大街298号', 34.345600, 108.943800, 4.5, 'medium', 90.00, '陕菜', '陕菜宴席', '029-69251425', '10:30-21:00', NULL, '陕菜正规军，葫芦鸡和温拌腰丝经典') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 6 AND name = '西安饭庄(东大街店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '子午路张记肉夹馍', 6, '雁塔区子午大道北段', 34.311600, 108.959800, 4.6, 'low', 20.00, '小吃', '腊汁肉夹馍', '029-69621442', '7:00-22:00', NULL, '白吉馍现打现烤，腊汁肉肥瘦相间') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 6 AND name = '子午路张记肉夹馍');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '老孙家泡馍(骡马市店)', 6, '碑林区东大街骡马市1号', 34.344600, 108.942800, 4.4, 'low', 55.00, '陕菜', '牛羊肉泡馍', '029-69991459', '9:00-21:00', NULL, '自己掰馍才是正经吃法') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 6 AND name = '老孙家泡馍(骡马市店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '魏家凉皮(钟楼店)', 6, '碑林区南大街18号', 34.343600, 108.941800, 4.1, 'low', 25.00, '小吃', '凉皮', '029-70361476', '8:00-22:00', NULL, '陕西连锁凉皮，麻酱和油泼各来一碗') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 6 AND name = '魏家凉皮(钟楼店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '醉长安(大唐不夜城店)', 6, '雁塔区慈恩路大唐不夜城', 34.321600, 108.969800, 4.4, 'medium', 130.00, '陕菜', '唐风陕菜', '029-70731493', '11:00-23:00', NULL, '唐风装修，适合游客体验陕菜') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 6 AND name = '醉长安(大唐不夜城店)');

-- ---------- 杭州 (city_id=7) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '外婆家(湖滨店)', 7, '上城区延安路258号', 30.278100, 120.153100, 4.4, 'low', 75.00, '浙菜', '杭帮家常', '0571-71101510', '10:30-21:00', NULL, '杭帮菜性价比之王，茶香鸡必点') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 7 AND name = '外婆家(湖滨店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '绿茶餐厅(龙井路店)', 7, '西湖区龙井路83号', 30.284100, 120.115100, 4.3, 'medium', 95.00, '浙菜', '面包诱惑', '0571-71471527', '10:30-21:30', NULL, '西湖边的网红杭帮菜，排队要趁早') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 7 AND name = '绿茶餐厅(龙井路店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '知味观(仁和路总店)', 7, '上城区仁和路83号', 30.278100, 120.155100, 4.5, 'medium', 100.00, '浙菜', '百年老字号', '0571-71841544', '7:00-21:00', NULL, '虾爆鳝面和猫耳朵，杭州人的老味道') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 7 AND name = '知味观(仁和路总店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '奎元馆(解放路店)', 7, '上城区解放路154号', 30.276100, 120.157100, 4.4, 'low', 40.00, '小吃', '虾爆鳝面', '0571-72211561', '6:30-21:00', NULL, '百年面馆，虾爆鳝面汤头鲜') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 7 AND name = '奎元馆(解放路店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '湖畔居茶楼(湖滨店)', 7, '上城区湖滨路27号', 30.280100, 120.154100, 4.4, 'medium', 90.00, '茶饮', '西湖龙井', '0571-72581578', '9:00-22:00', NULL, '临湖喝茶，一壶龙井坐一下午') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 7 AND name = '湖畔居茶楼(湖滨店)');

-- ---------- 重庆 (city_id=8) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '珮姐老火锅(较场口店)', 8, '渝中区民生路23号', 29.569000, 106.547600, 4.7, 'medium', 130.00, '火锅', '老火锅', '023-72951595', '11:00-次日4:00', NULL, '重庆排队最狠的火锅之一，九宫格必点') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 8 AND name = '珮姐老火锅(较场口店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '周师兄火锅(观音桥店)', 8, '江北区建新北路8号', 29.573000, 106.561600, 4.6, 'medium', 120.00, '火锅', '鲜货火锅', '023-73321612', '11:00-次日3:00', NULL, '鲜毛肚现切，锅底辣得痛快') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 8 AND name = '周师兄火锅(观音桥店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '山城小汤圆(解放碑店)', 8, '渝中区八一路好吃街', 29.567000, 106.551600, 4.3, 'low', 15.00, '小吃', '小汤圆', '023-73691629', '9:00-22:00', NULL, '吃完火锅来一碗，解辣神器') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 8 AND name = '山城小汤圆(解放碑店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '陶然居(大坪店)', 8, '渝中区大坪正街', 29.533000, 106.531600, 4.4, 'medium', 100.00, '重庆菜', '江湖菜', '023-74061646', '11:00-21:30', NULL, '重庆江湖菜代表，辣子鸡分量惊人') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 8 AND name = '陶然居(大坪店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '朝天门火锅(南滨路店)', 8, '南岸区南滨路东段', 29.553000, 106.557600, 4.5, 'high', 180.00, '火锅', '江景火锅', '023-74431663', '11:00-次日2:00', NULL, '江边吃火锅看夜景，价格贵在视野') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 8 AND name = '朝天门火锅(南滨路店)');

-- ---------- 苏州 (city_id=9) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '松鹤楼(观前街店)', 9, '姑苏区观前街141号', 31.302900, 120.587300, 4.5, 'medium', 140.00, '苏菜', '松鼠鳜鱼', '0512-74801680', '10:30-21:00', NULL, '苏帮菜代表，松鼠鳜鱼酸甜适口') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 9 AND name = '松鹤楼(观前街店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '得月楼(太监弄店)', 9, '姑苏区太监弄27号', 31.303900, 120.586300, 4.6, 'high', 200.00, '苏菜', '苏帮宴席', '0512-75171697', '11:00-14:00,17:00-21:00', NULL, '老字号苏帮菜，适合正式聚餐') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 9 AND name = '得月楼(太监弄店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '同得兴(十全街店)', 9, '姑苏区十全街624号', 31.301900, 120.591300, 4.5, 'low', 40.00, '小吃', '苏式汤面', '0512-75541714', '6:00-13:30', NULL, '一碗焖肉面，苏州人的早饭仪式感') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 9 AND name = '同得兴(十全街店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '朱鸿兴(观前店)', 9, '姑苏区观前街75号', 31.300900, 120.587300, 4.3, 'low', 35.00, '小吃', '苏式面', '0512-75911731', '6:00-20:00', NULL, '老字号面馆，枫镇大面夏天限定') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 9 AND name = '朱鸿兴(观前店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '黄天源(观前街店)', 9, '姑苏区观前街86号', 31.301900, 120.586300, 4.3, 'low', 30.00, '甜品', '苏式糕点', '0512-76281748', '8:00-21:00', NULL, '糕团老铺，薄荷糕和梅花糕都好') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 9 AND name = '黄天源(观前街店)');

-- ---------- 南京 (city_id=10) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '南京大牌档(德基广场店)', 10, '秦淮区中山南路1号德基广场', 32.060300, 118.794900, 4.5, 'medium', 100.00, '淮扬菜', '金陵菜', '025-76651765', '10:30-22:00', NULL, '盐水鸭、狮子头、糖芋苗一次吃齐') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 10 AND name = '南京大牌档(德基广场店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '马祥兴菜馆(云南北路店)', 10, '鼓楼区云南北路32号', 32.070300, 118.786900, 4.4, 'medium', 120.00, '淮扬菜', '百年清真', '025-77021782', '10:30-21:00', NULL, '百年清真老店，美人肝和蛋烧卖是绝活') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 10 AND name = '马祥兴菜馆(云南北路店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '李记清真馆(明瓦廊店)', 10, '秦淮区明瓦廊18号', 32.052300, 118.796900, 4.6, 'low', 30.00, '小吃', '牛肉锅贴', '025-77391799', '6:30-21:00', NULL, '锅贴底脆汁多，配一碗牛肉汤') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 10 AND name = '李记清真馆(明瓦廊店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '小潘记鸭血粉丝汤', 10, '秦淮区夫子庙贡院街', 32.030300, 118.790900, 4.4, 'low', 22.00, '小吃', '鸭血粉丝', '025-77761816', '8:00-22:00', NULL, '南京人的深夜慰藉，鸭血嫩滑') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 10 AND name = '小潘记鸭血粉丝汤');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '金陵饭店梅苑', 10, '鼓楼区汉中路2号', 32.066300, 118.794900, 4.6, 'high', 280.00, '淮扬菜', '精致淮扬', '025-78131833', '11:00-14:00,17:00-21:30', NULL, '金陵饭店的老牌中餐厅，淮扬菜做得规矩') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 10 AND name = '金陵饭店梅苑');

-- ---------- 武汉 (city_id=11) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '户部巷蔡林记(户部巷店)', 11, '武昌区户部巷8号', 30.586800, 114.311500, 4.3, 'low', 20.00, '小吃', '热干面', '027-78501850', '6:00-21:00', NULL, '热干面配芝麻酱，武汉过早的标配') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 11 AND name = '户部巷蔡林记(户部巷店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '湖锦酒楼(汉口店)', 11, '江汉区新华路238号', 30.602800, 114.295500, 4.5, 'medium', 130.00, '湖北菜', '鄂菜', '027-78871867', '11:00-14:00,17:00-21:00', NULL, '排骨藕汤和武昌鱼，湖北宴客首选') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 11 AND name = '湖锦酒楼(汉口店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '老通城(吉庆街店)', 11, '江岸区吉庆街', 30.600800, 114.311500, 4.4, 'low', 45.00, '小吃', '豆皮', '027-79241884', '7:00-21:00', NULL, '三鲜豆皮外层焦脆，内里软糯') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 11 AND name = '老通城(吉庆街店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '艳阳天(解放大道店)', 11, '江汉区解放大道684号', 30.606800, 114.291500, 4.3, 'medium', 110.00, '湖北菜', '鄂菜家常', '027-79611901', '10:30-21:00', NULL, '武汉本地人常去的鄂菜馆，分量足') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 11 AND name = '艳阳天(解放大道店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '四季美汤包(户部巷店)', 11, '武昌区户部巷25号', 30.586800, 114.312500, 4.2, 'low', 30.00, '小吃', '汤包', '027-79981918', '7:00-20:00', NULL, '汤包皮薄汤足，先咬破吸汤再吃') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 11 AND name = '四季美汤包(户部巷店)');

-- ---------- 长沙 (city_id=12) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '费大厨辣椒炒肉(五一广场店)', 12, '芙蓉区五一大道', 28.230200, 112.938800, 4.6, 'medium', 85.00, '湘菜', '辣椒炒肉', '0731-80351935', '11:00-21:30', NULL, '一道辣椒炒肉打天下，下饭神器') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 12 AND name = '费大厨辣椒炒肉(五一广场店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '文和友老长沙龙虾馆(海信广场店)', 12, '天心区湘江中路二段36号', 28.220200, 112.932800, 4.4, 'high', 180.00, '湘菜', '口味虾', '0731-80721952', '11:00-次日2:00', NULL, '复古老长沙场景，口味虾是招牌') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 12 AND name = '文和友老长沙龙虾馆(海信广场店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '炊烟时代(坡子街店)', 12, '天心区坡子街', 28.222200, 112.940800, 4.5, 'medium', 95.00, '湘菜', '小炒黄牛肉', '0731-81091969', '11:00-22:00', NULL, '小炒黄牛肉嫩到入口即化') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 12 AND name = '炊烟时代(坡子街店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '黑色经典臭豆腐(坡子街店)', 12, '天心区坡子街111号', 28.222200, 112.941800, 4.3, 'low', 15.00, '小吃', '臭豆腐', '0731-81461986', '10:00-23:00', NULL, '外酥里嫩，长沙街头必吃') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 12 AND name = '黑色经典臭豆腐(坡子街店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '大龙燚火锅(解放西路店)', 12, '芙蓉区解放西路', 28.229200, 112.942800, 4.4, 'medium', 120.00, '火锅', '川渝火锅', '0731-81832003', '11:00-次日3:00', NULL, '长沙夜宵圈的火锅老面孔') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 12 AND name = '大龙燚火锅(解放西路店)');

-- ---------- 厦门 (city_id=13) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '黄则和花生汤(中山路店)', 13, '思明区中山路22号', 24.473800, 118.089400, 4.3, 'low', 18.00, '小吃', '花生汤', '0592-82202020', '8:00-22:00', NULL, '一碗花生汤配一根油条，闽南早饭') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 13 AND name = '黄则和花生汤(中山路店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '阿杰五香(八市店)', 13, '思明区营平路', 24.471800, 118.087400, 4.4, 'low', 40.00, '闽菜', '五香卷', '0592-82572037', '9:00-20:00', NULL, '八市里的五香卷，现炸最香') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 13 AND name = '阿杰五香(八市店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '宴遇(中华城店)', 13, '思明区思明南路中华城', 24.476800, 118.091400, 4.5, 'medium', 140.00, '闽菜', '闽南菜', '0592-82942054', '11:00-21:30', NULL, '把闽南菜做出精细感，环境也好') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 13 AND name = '宴遇(中华城店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '沙茶面(乌糖沙茶面)', 13, '思明区局口街', 24.474800, 118.090400, 4.5, 'low', 25.00, '小吃', '沙茶面', '0592-83312071', '8:00-21:00', NULL, '沙茶汤头浓，加料自由搭配') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 13 AND name = '沙茶面(乌糖沙茶面)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '鹭江宾馆观海餐厅', 13, '思明区鹭江道54号', 24.475800, 118.086400, 4.4, 'high', 220.00, '闽菜', '海景闽菜', '0592-83682088', '11:00-14:00,17:00-21:00', NULL, '对面就是鼓浪屿，海景配闽菜') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 13 AND name = '鹭江宾馆观海餐厅');

-- ---------- 青岛 (city_id=14) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '春和楼(中山路店)', 14, '市南区中山路146号', 36.067100, 120.376600, 4.4, 'medium', 110.00, '鲁菜', '百年鲁菜', '0532-84052105', '10:30-21:00', NULL, '青岛老字号鲁菜，葱烧海参做得好') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 14 AND name = '春和楼(中山路店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '双合园(台东店)', 14, '市北区台东三路', 36.077100, 120.390600, 4.3, 'low', 70.00, '鲁菜', '家常鲁菜', '0532-84422122', '10:00-21:00', NULL, '本地人聚餐的鲁菜馆，量大实惠') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 14 AND name = '双合园(台东店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '船歌鱼水饺(云霄路店)', 14, '市南区云霄路18号', 36.069100, 120.372600, 4.6, 'medium', 130.00, '海鲜', '鲅鱼水饺', '0532-84792139', '11:00-21:30', NULL, '鲅鱼水饺和辣炒蛤蜊，青岛味道') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 14 AND name = '船歌鱼水饺(云霄路店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '开海红岛海鲜(崂山店)', 14, '崂山区香港东路', 36.087100, 120.412600, 4.5, 'medium', 150.00, '海鲜', '海鲜现做', '0532-85162156', '11:00-22:00', NULL, '海鲜按斤称，蒸炒都有') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 14 AND name = '开海红岛海鲜(崂山店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '劈柴院豆腐脑', 14, '市南区江宁路劈柴院', 36.067100, 120.377600, 4.1, 'low', 15.00, '小吃', '豆腐脑', '0532-85532173', '6:30-20:00', NULL, '老城区早点摊，豆腐脑咸口') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 14 AND name = '劈柴院豆腐脑');

-- ---------- 昆明 (city_id=15) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '建新园(东风西路店)', 15, '五华区东风西路', 25.040900, 102.714300, 4.4, 'low', 35.00, '云南菜', '过桥米线', '0871-85902190', '7:00-21:00', NULL, '过桥米线老字号，汤头滚烫') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 15 AND name = '建新园(东风西路店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '福照楼(翠湖店)', 15, '五华区翠湖南路', 25.044900, 102.716300, 4.6, 'medium', 110.00, '云南菜', '汽锅鸡', '0871-86272207', '11:00-21:00', NULL, '汽锅鸡原汤清甜，云南菜代表') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 15 AND name = '福照楼(翠湖店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '老滇山寨(南亚店)', 15, '西山区滇池路南亚风情第壹城', 25.018900, 102.738300, 4.5, 'medium', 120.00, '云南菜', '云南山野菜', '0871-86642224', '11:00-22:00', NULL, '野生菌和山茅野菜，季节性强') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 15 AND name = '老滇山寨(南亚店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '文山荷鲜居', 15, '五华区文林街', 25.046900, 102.719300, 4.3, 'low', 30.00, '小吃', '小锅米线', '0871-87012241', '7:00-20:00', NULL, '小锅米线现煮，酸辣开胃') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 15 AND name = '文山荷鲜居');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '咖啡厂牌·光宗三号', 15, '五华区钱局街', 25.043900, 102.718300, 4.5, 'medium', 45.00, '咖啡', '云南豆', '0871-87382258', '9:30-22:00', NULL, '云南本地咖啡豆，产地优势明显') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 15 AND name = '咖啡厂牌·光宗三号');

-- 合计 75 家
SELECT city_id, COUNT(*) AS cnt FROM restaurant GROUP BY city_id ORDER BY city_id;
