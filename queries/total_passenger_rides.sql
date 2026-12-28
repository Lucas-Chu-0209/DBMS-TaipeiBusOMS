-- Query Level: 簡單 (Simple)
# 選取特定路線及特定時段
SET @line_id    = 1;
SET @start_date = '2026-12-25';
SET @end_date   = '2026-12-26';

# 將起始日期和 (結束日期 + 1 天) 轉換成完整時間格式
SET @range_start = TIMESTAMP(@start_date, '00:00:00');
SET @range_end   = TIMESTAMP(DATE_ADD(@end_date, INTERVAL 1 DAY), '00:00:00');

# 查詢特定時間內特定路線的總載客量
SELECT
    l.line_id,
    l.name AS line_name,
    COUNT(pr.ride_id) AS total_passenger_rides
FROM `lines` AS l
INNER JOIN trips AS t
    ON l.line_id = t.line_id
INNER JOIN passenger_rides AS pr
    ON t.trip_id = pr.trip_id
WHERE l.line_id = @line_id
  AND t.actual_start_time < @range_end
  AND (
        t.actual_end_time >= @range_start
        OR t.actual_end_time IS NULL
      )
GROUP BY
    l.line_id,
    l.name;
