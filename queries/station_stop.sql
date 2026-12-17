-- Query Level: 中等 (Medium)
SET @station_id = 1;
SET @stop_id = 1;

SELECT
    l.line_id,
    l.name AS line_name
FROM `lines` AS l
WHERE EXISTS (
    SELECT 1
    FROM route_stop_orders AS rso
    WHERE rso.line_id = l.line_id
      AND rso.station_id = @station_id
      AND rso.stop_id = @stop_id
)
ORDER BY l.name, l.line_id;