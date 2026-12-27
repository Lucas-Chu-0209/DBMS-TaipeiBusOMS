-- Query Level: 中等 (Medium)
# 選取特定司機及特定時段
SET @driver_id = '1d34e06e-9499-54c4-819d-31bd8a691cce'; 
SET @start_date = '2026-12-25'; 
SET @end_date = '2026-12-26'; 

# 將起始日期和(結束日期+1)轉換成完整時間格式
SET @from_at = TIMESTAMP(@start_date, '00:00:00'); 
SET @to_at = TIMESTAMP(DATE_ADD(@end_date, INTERVAL 1 DAY), '00:00:00');
	
	# 選取資料：driver_id, name, total_hours
	SELECT
   d.driver_id,
   d.name,
   # 計算特定時段內司機總值班時數
   ROUND(
       SUM(sub.clipped_seconds) / 3600,
       2
   ) AS total_hours
FROM drivers AS d
INNER JOIN (
   # 先在子查詢篩出符合時間重疊的班次，並計算每一筆裁切後的有效秒數
   SELECT
       ds.driver_id,
       GREATEST(
           0,
           TIMESTAMPDIFF(
               SECOND,
               GREATEST(ds.clock_in_time, @from_at),
               LEAST(COALESCE(ds.clock_out_time, NOW()), @to_at)
           )
       ) AS clipped_seconds
   FROM driver_shifts AS ds
   WHERE ds.driver_id = @driver_id
     AND ds.clock_in_time < @to_at
     AND (
           ds.clock_out_time >= @from_at
           OR ds.clock_out_time IS NULL
         )
) AS sub
   ON d.driver_id = sub.driver_id
GROUP BY
   d.driver_id,
   d.name;
