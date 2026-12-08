-- 餐厅配图：按菜系映射到随服务部署的示意图（8 张覆盖 25 个菜系标签）
-- 背景：此前为了避开"随机图语义错位"去掉了餐厅图片，只剩菜系渐变卡；用户反馈希望有图。
-- 折中方案：用菜系对应的示意图，并在前端明确标注"示意图"，不冒充该店实拍。
-- 幂等：按 cuisine_type 整体 UPDATE，可重复执行。
SET NAMES utf8mb4;

UPDATE restaurant SET image_url = '/api/attractions/media/local/hotpot.jpg'
 WHERE cuisine_type IN ('火锅', '重庆菜', '川菜', '湘菜');

UPDATE restaurant SET image_url = '/api/attractions/media/local/roast-duck.jpg'
 WHERE cuisine_type IN ('北京菜', '鲁菜', '西北菜', '清真', '陕菜');

UPDATE restaurant SET image_url = '/api/attractions/media/local/dimsum.jpg'
 WHERE cuisine_type IN ('粤菜', '潮汕菜', '闽菜', '海鲜');

UPDATE restaurant SET image_url = '/api/attractions/media/local/jiangnan.jpg'
 WHERE cuisine_type IN ('上海菜', '苏菜', '浙菜', '淮扬菜');

UPDATE restaurant SET image_url = '/api/attractions/media/local/noodles.jpg'
 WHERE cuisine_type IN ('云南菜', '滇菜', '湖北菜', '鄂菜');

UPDATE restaurant SET image_url = '/api/attractions/media/local/snacks.jpg'
 WHERE cuisine_type = '小吃';

UPDATE restaurant SET image_url = '/api/attractions/media/local/cafe.jpg'
 WHERE cuisine_type IN ('咖啡', '茶饮');

UPDATE restaurant SET image_url = '/api/attractions/media/local/dessert.jpg'
 WHERE cuisine_type = '甜品';

-- 兜底：仍未匹配到的菜系给小吃图，避免出现空图
UPDATE restaurant SET image_url = '/api/attractions/media/local/snacks.jpg'
 WHERE image_url IS NULL OR image_url = '';
