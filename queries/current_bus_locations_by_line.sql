-- Query Level: 中等 (Medium)
-- Purpose: 查看特定路線的所有目前公車位置
-- Input: line_id (buslineID), as_of (查詢基準時間；靜態資料測試用)
-- Output: busID, busLicensePlate, busLatitude, busLongitude, lastUpdatedTime

SET @line_id = 348;
SET @as_of = '2026-12-25 15:40:00';

SELECT
    b.bus_id AS busID,
    b.license_plate AS busLicensePlate,
    bl.latitude AS busLatitude,
    bl.longitude AS busLongitude,
    bl.`time` AS lastUpdatedTime
FROM trips AS t
JOIN buses AS b
    ON b.bus_id = t.bus_id
JOIN bus_locations AS bl
    ON bl.trip_id = t.trip_id
JOIN (
    SELECT
        trip_id,
        MAX(`time`) AS latest_time
    FROM bus_locations
    WHERE `time` <= @as_of
    GROUP BY trip_id
) AS latest_loc
    ON latest_loc.trip_id = bl.trip_id
   AND latest_loc.latest_time = bl.`time`
WHERE t.line_id = @line_id
  AND t.actual_start_time <= @as_of
  AND (t.actual_end_time IS NULL OR t.actual_end_time > @as_of)
ORDER BY bl.`time` DESC, b.bus_id;
