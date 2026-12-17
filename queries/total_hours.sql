-- Query Level: 簡單 (Simple)
# 選取特定司機及特定時段
SET @driver_id = 1; 
SET @start_date = '2026-12-01'; 
SET @end_date = '2026-12-15'; 

# 將起始日期和(結束日期+1)轉換成完整時間格式
SET @range_start = TIMESTAMP(@start_date, '00:00:00'); 
SET @range_end = TIMESTAMP(DATE_ADD(@end_date, INTERVAL 1 DAY), '00:00:00');
	
	# 選取資料：driver_id, name, total_hours
	SELECT
d.driver_id, 
d.name, 
# 計算特定時段內司機總值班時數
ROUND( 
SUM( 
	# 避免出現負數
GREATEST( 0, 
TIMESTAMPDIFF( 
SECOND, 
GREATEST(ds.clock_in_time, @range_start), 
LEAST(COALESCE(ds.clock_out_time, NOW()), @range_end
) 
) 
)
 ) / 3600, 
2 
) AS total_hours
		# COALESCE：回傳第一個不是NULL的值
# 若司機尚未下班，ds.clock_out_time會是NULL，此時以當下時間NOW()計算時數

# 使用的table：drivers, driver_shifts
FROM drivers AS d 
INNER JOIN driver_shifts AS ds ON d.driver_id = ds.driver_id 

# 只紀錄「打卡期間和選取時段重疊時」的總時數
WHERE d.driver_id = @driver_id 
AND ds.clock_in_time < @range_end 
AND ( ds.clock_out_time >= @range_start OR ds.clock_out_time IS NULL ) 
GROUP BY d.driver_id, d.name
