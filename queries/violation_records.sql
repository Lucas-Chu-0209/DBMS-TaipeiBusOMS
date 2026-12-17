-- Query Level: 簡單 (Simple)
SET SESSION time_zone = '+08:00';

-- 每次查詢只修改這裡的輸入值。
SET @driver_id  = 1;
SET @start_date = '2026-12-01';
SET @end_date   = '2026-12-15';

-- 轉換成 DATETIME 型別
SET @from_at = CAST(@start_date AS DATETIME);
SET @to_at   = CAST(DATE_ADD(@end_date, INTERVAL 1 DAY) AS DATETIME);

# 司機資料：driver_id, name, company_id
# 違規紀錄 ：violation_id, trip_id, description, penalty_points, fine_amount
SELECT
d.driver_id,
d.name,
d.company_id,
dv.violation_id,
dv.trip_id,
t.actual_start_time,
t.actual_end_time,
dv.description,
dv.penalty_points,
dv.fine_amount

# 使用的table：drivers, trips, drivers_violations
FROM drivers AS d
INNER JOIN trips AS t ON d.driver_id = t.driver_id
INNER JOIN driver_violations AS dv ON t.trip_id = dv.trip_id

# 只紀錄「trips和選取時段重疊時」的發生的違規事件
WHERE d.driver_id = @driver_id
AND t.actual_start_time <  @range_end
 AND (t.actual_end_time >= @range_start
  	OR t.actual_end_time IS NULL)

