-- Query Level: 進階 (Advanced)
-- 指定公車路線。NULL 表示包含該路線的所有變體。
SET @line_id = 10;
SET @route_id = NULL;

-- 自動選擇一筆落在車次實際行駛期間內的到站時間。
SET @as_of = (
    SELECT MAX(a.`time`)
    FROM bus_arrivals AS a
    JOIN trips AS t ON t.trip_id = a.trip_id
    WHERE t.line_id = @line_id
      AND (@route_id IS NULL OR t.route_id = @route_id)
      AND t.actual_start_time <= a.`time`
      AND (t.actual_end_time IS NULL OR t.actual_end_time > a.`time`)
);

-- 第一張結果表：確認這次查詢使用的完整時間。
SELECT DATE_FORMAT(@as_of, '%Y-%m-%d %H:%i:%s') AS test_as_of;

-- 第二張結果表：列出當時各行駛中車次的最近到站站牌。
WITH active_trips AS (
    SELECT t.trip_id, t.bus_id, t.line_id, t.route_id
    FROM trips AS t
    WHERE t.line_id = @line_id
      AND (@route_id IS NULL OR t.route_id = @route_id)
      AND t.actual_start_time <= @as_of
      AND (t.actual_end_time IS NULL OR t.actual_end_time > @as_of)
),
ranked_arrivals AS (
    SELECT
        a.trip_id,
        a.stop_order,
        a.`time` AS last_arrival_at,
        ROW_NUMBER() OVER (
            PARTITION BY a.trip_id
            ORDER BY a.`time` DESC, a.stop_order DESC
        ) AS arrival_rank
    FROM bus_arrivals AS a
    JOIN active_trips AS t ON t.trip_id = a.trip_id
    WHERE a.`time` <= @as_of
)
SELECT
    t.trip_id,
    t.bus_id,
    t.line_id,
    l.name AS line_name,
    t.route_id,
    r.route_type,
    r.is_outbound,
    rso.station_id,
    rso.stop_id,
    s.name AS station_name,
    a.stop_order AS last_stop_order,
    a.last_arrival_at
FROM active_trips AS t
JOIN `lines` AS l ON l.line_id = t.line_id
JOIN routes AS r
    ON r.line_id = t.line_id
   AND r.route_id = t.route_id
LEFT JOIN ranked_arrivals AS a
    ON a.trip_id = t.trip_id
   AND a.arrival_rank = 1
LEFT JOIN route_stop_orders AS rso
    ON rso.line_id = t.line_id
   AND rso.route_id = t.route_id
   AND rso.stop_order = a.stop_order
LEFT JOIN stations AS s ON s.station_id = rso.station_id
ORDER BY t.trip_id;