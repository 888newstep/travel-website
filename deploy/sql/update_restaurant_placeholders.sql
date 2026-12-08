-- 未匹配到真实门店照片的餐厅：改用定制示意卡片（每家唯一，带门店名）
SET NAMES utf8mb4;

UPDATE restaurant SET image_url = '/api/attractions/media/local/rest-7.png' WHERE id = 7;  -- 成都 小龙坎火锅(春熙路店)
UPDATE restaurant SET image_url = '/api/attractions/media/local/rest-9.png' WHERE id = 9;  -- 西安 德发长饺子馆
UPDATE restaurant SET image_url = '/api/attractions/media/local/rest-13.png' WHERE id = 13;  -- 长沙 炊烟时代(步行街店)
UPDATE restaurant SET image_url = '/api/attractions/media/local/rest-15.png' WHERE id = 15;  -- 青岛 船歌鱼水饺(麦岛路店)
UPDATE restaurant SET image_url = '/api/attractions/media/local/rest-16.png' WHERE id = 16;  -- 昆明 翠湖宾馆中餐厅
UPDATE restaurant SET image_url = '/api/attractions/media/local/rest-18.png' WHERE id = 18;  -- 杭州 桂满陇(西湖银泰店)
UPDATE restaurant SET image_url = '/api/attractions/media/local/rest-33.png' WHERE id = 33;  -- 广州 潮汕牛肉火锅(岗顶店)
UPDATE restaurant SET image_url = '/api/attractions/media/local/rest-34.png' WHERE id = 34;  -- 深圳 潮乐园(福田店)
UPDATE restaurant SET image_url = '/api/attractions/media/local/rest-36.png' WHERE id = 36;  -- 深圳 八合里海记牛肉店(南山店)
UPDATE restaurant SET image_url = '/api/attractions/media/local/rest-48.png' WHERE id = 48;  -- 西安 醉长安(大唐不夜城店)
UPDATE restaurant SET image_url = '/api/attractions/media/local/rest-68.png' WHERE id = 68;  -- 南京 金陵饭店梅苑
UPDATE restaurant SET image_url = '/api/attractions/media/local/rest-76.png' WHERE id = 76;  -- 长沙 炊烟时代(坡子街店)
UPDATE restaurant SET image_url = '/api/attractions/media/local/rest-78.png' WHERE id = 78;  -- 长沙 大龙燚火锅(解放西路店)
UPDATE restaurant SET image_url = '/api/attractions/media/local/rest-86.png' WHERE id = 86;  -- 青岛 船歌鱼水饺(云霄路店)
UPDATE restaurant SET image_url = '/api/attractions/media/local/rest-87.png' WHERE id = 87;  -- 青岛 开海红岛海鲜(崂山店)
UPDATE restaurant SET image_url = '/api/attractions/media/local/rest-93.png' WHERE id = 93;  -- 昆明 咖啡厂牌·光宗三号

-- 共 16 张
