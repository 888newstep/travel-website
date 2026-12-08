-- 景点实时状态种子：原来只有 20 条（且 weather 是乱码），实时页四个指标全 0、
-- 列表无从展示。这里为全部 100 个景点生成确定性快照（按 id 派生，可重复执行）。
-- 说明：演示环境没有真实客流采集，数值为按 id 派生的模拟值，仅在本地/演示库使用。
SET NAMES utf8mb4;

DELETE FROM attraction_realtime_status;

-- 新鲜度分布：绝大多数在 24 分钟内（id%8 派生出 0/3/6/.../21 分钟），
-- 每 8 个留 1 个「采集滞后」（45-75 分钟），这样 need-sync 列表既不恒空也不占多数。
INSERT INTO attraction_realtime_status (attraction_id, weather, temperature, crowd_count, crowd_level, update_time, created_at, deleted)
SELECT a.id,
       ELT(a.id % 4 + 1, '晴', '多云', '阴', '小雨'),
       2 + (a.id * 7) % 16,
       800 + (a.id * 137) % 5200,
       1 + (a.id % 5),
       CASE
           WHEN a.id % 8 = 0 THEN DATE_SUB(NOW(), INTERVAL (45 + (a.id % 4) * 10) MINUTE)
           ELSE DATE_SUB(NOW(), INTERVAL ((a.id % 8) * 3) MINUTE)
       END,
       CASE
           WHEN a.id % 8 = 0 THEN DATE_SUB(NOW(), INTERVAL (45 + (a.id % 4) * 10) MINUTE)
           ELSE DATE_SUB(NOW(), INTERVAL ((a.id % 8) * 3) MINUTE)
       END,
       0
  FROM attraction a
 ORDER BY a.id;

-- 结果：待同步阈值 30 分钟时，约 12 条记录落进 need-sync，其余保持新鲜
