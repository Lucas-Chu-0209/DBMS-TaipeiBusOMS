-- Query Level: 中等 (Medium)
SET SESSION time_zone = '+08:00';

-- 每次查詢只修改這裡的輸入值。
SET @driver_id  = '1d34e06e-9499-54c4-819d-31bd8a691cce';
SET @start_date = '2026-12-25';
SET @end_date   = '2026-12-26';

-- 轉換成 DATETIME 型別
SET @from_at = CAST(@start_date AS DATETIME);
SET @to_at   = CAST(DATE_ADD(@end_date, INTERVAL 1 DAY) AS DATETIME);

# 司機資料：driver_id, name, company_id
# 違規紀錄 ：violation_id, trip_id, description, penalty_points, fine_amount
SELECT
   d.driver_id,
   d.name,
   d.company_id,
   sub.violation_id,
   sub.trip_id,
   sub.actual_start_time,
   sub.actual_end_time,
   sub.description,
   sub.penalty_points,
   sub.fine_amount
FROM drivers AS d
INNER JOIN (
   SELECT
       t.driver_id,
       dv.violation_id,
       dv.trip_id,
       t.actual_start_time,
       t.actual_end_time,
       dv.description,
       dv.penalty_points,
       dv.fine_amount
   FROM trips AS t
   INNER JOIN driver_violations AS dv
       ON t.trip_id = dv.trip_id
   WHERE t.driver_id = @driver_id
     AND t.actual_start_time < @to_at
     AND (
           t.actual_end_time >= @from_at
           OR t.actual_end_time IS NULL
         )
) AS sub
   ON d.driver_id = sub.driver_id;
