-- Query Level: 進階 (Advanced)
-- Query 01: Bus Occupancy
-- Purpose: Check the current occupancy of a specific bus
-- Input: bus_id
-- Output: passenger count, capacity, occupancy rate,
--         and crowding level

USE taipei_bus_db;
SET @bus_id = '請輸入公車ID';

WITH current_trip AS (
    SELECT trip_id, bus_id
    FROM trips
    WHERE bus_id = @bus_id
      AND actual_start_time <= NOW()
      AND (actual_end_time IS NULL OR actual_end_time > NOW())
    ORDER BY actual_start_time DESC, trip_id DESC
    LIMIT 1
),
occupancy AS (
    SELECT
        t.bus_id,
        t.trip_id,
        COUNT(pr.board_stop_order) - COUNT(pr.alight_stop_order)
            AS passenger_count,
        bm.standing_capacity + bm.seating_capacity
            AS total_capacity
    FROM current_trip t
    JOIN buses b ON t.bus_id = b.bus_id
    JOIN bus_models bm ON b.bus_model_id = bm.bus_model_id
    LEFT JOIN passenger_rides pr ON t.trip_id = pr.trip_id
    GROUP BY t.bus_id, t.trip_id,
             bm.standing_capacity, bm.seating_capacity
)
SELECT *,
    ROUND(passenger_count * 100.0 /
          NULLIF(total_capacity, 0), 2) AS occupancy_rate,
    CASE
        WHEN total_capacity <= 0 THEN '無法判定'
        WHEN passenger_count * 100.0 / total_capacity < 30 THEN '輕鬆'
        WHEN passenger_count * 100.0 / total_capacity < 70 THEN '中等'
        ELSE '擁擠'
    END AS crowding_level
FROM occupancy;
