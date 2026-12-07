-- 图片地址修复：把不存在的占位域名替换为可用的确定性图片源
-- 影响表：user / city / attraction / route / travel_note / restaurant
-- 幂等：只替换仍包含旧域名的行

SET NAMES utf8mb4;

UPDATE `user`
SET avatar = CONCAT('https://picsum.photos/seed/avatar-',
                    SUBSTRING_INDEX(SUBSTRING_INDEX(avatar, '/', -1), '.', 1),
                    '/200/200')
WHERE avatar LIKE 'https://avatar1.com/%';

UPDATE `city`
SET cover_image = CONCAT('https://picsum.photos/seed/cityimg-',
                         SUBSTRING_INDEX(SUBSTRING_INDEX(cover_image, '/', -1), '.', 1),
                         '/800/500')
WHERE cover_image LIKE 'https://cityimg.com/%';

UPDATE `attraction`
SET images = REPLACE(REPLACE(images, 'https://attracimg.com/', 'https://picsum.photos/seed/attracimg-'), '.jpg', '/800/500')
WHERE images LIKE '%https://attracimg.com/%';

UPDATE `route`
SET cover_image = CONCAT('https://picsum.photos/seed/routeimg-',
                         SUBSTRING_INDEX(SUBSTRING_INDEX(cover_image, '/', -1), '.', 1),
                         '/800/500')
WHERE cover_image LIKE 'https://routeimg.com/%';

UPDATE `travel_note`
SET cover_image = CONCAT('https://picsum.photos/seed/travelimg-',
                         SUBSTRING_INDEX(SUBSTRING_INDEX(cover_image, '/', -1), '.', 1),
                         '/800/500')
WHERE cover_image LIKE 'https://travelimg.com/%';

UPDATE `restaurant`
SET image_url = CONCAT('https://picsum.photos/seed/restaurantimg-',
                       SUBSTRING_INDEX(SUBSTRING_INDEX(image_url, '/', -1), '.', 1),
                       '/800/500')
WHERE image_url LIKE 'https://restaurantimg.com/%';

-- 校验：应为 0
SELECT 'user' AS tbl, COUNT(*) AS remaining FROM `user` WHERE avatar LIKE '%img.com/%'
UNION ALL SELECT 'city', COUNT(*) FROM `city` WHERE cover_image LIKE '%img.com/%'
UNION ALL SELECT 'attraction', COUNT(*) FROM `attraction` WHERE images LIKE '%img.com/%'
UNION ALL SELECT 'route', COUNT(*) FROM `route` WHERE cover_image LIKE '%img.com/%'
UNION ALL SELECT 'travel_note', COUNT(*) FROM `travel_note` WHERE cover_image LIKE '%img.com/%'
UNION ALL SELECT 'restaurant', COUNT(*) FROM `restaurant` WHERE image_url LIKE '%img.com/%';
