-- 第二批点评：再补 1-2 条/景点，让详情页不至于只有两条
SET NAMES utf8mb4;
INSERT INTO attraction_review (attraction_id, user_id, rating, content)
SELECT a.id, u.uid, u.rating, u.content
FROM attraction a
JOIN (
  SELECT 11 AS uid, 5 AS rating, '来过好几次了，每次都能发现之前没注意的细节。' AS content
  UNION ALL SELECT 12, 4, '建议避开节假日，平时来体验好很多。'
  UNION ALL SELECT 13, 5, '值得慢慢逛，赶时间的话会错过不少东西。'
  UNION ALL SELECT 14, 4, '周边配套成熟，吃饭和停车都方便。'
  UNION ALL SELECT 15, 4, '现场比照片更好看，不虚此行。'
) u ON (a.id * 3 + u.uid) % 7 = 0
WHERE NOT EXISTS (
  SELECT 1 FROM attraction_review r WHERE r.attraction_id = a.id AND r.user_id = u.uid
);
SELECT COUNT(*) AS total_reviews, COUNT(DISTINCT attraction_id) AS covered FROM attraction_review;
