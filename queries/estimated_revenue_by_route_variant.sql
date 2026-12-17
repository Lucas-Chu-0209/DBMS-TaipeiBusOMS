-- Query Level: 簡單 (Simple)
SET @line_id = 10;
SET @route_id = 1;
SET @from_at = '2026-12-05 08:00:00';
SET @to_at = '2026-12-05 23:59:00';

SELECT
    r.line_id,
    l.name AS line_name,
    r.route_id,
    r.route_type,
    r.is_outbound,
    @from_at AS from_at,
    @to_at AS to_at,
    COUNT(pr.ride_id) AS ride_count,
    COALESCE(SUM(sct.base_fare), 0.00) AS estimated_revenue
FROM routes AS r
JOIN `lines` AS l ON l.line_id = r.line_id
LEFT JOIN trips AS t
    ON t.line_id = r.line_id
   AND t.route_id = r.route_id
   AND t.scheduled_start_time >= @from_at
   AND t.scheduled_start_time < @to_at
LEFT JOIN passenger_rides AS pr ON pr.trip_id = t.trip_id
LEFT JOIN smart_card AS sc ON sc.card_id = pr.card_id
LEFT JOIN smart_card_types AS sct ON sct.card_type_id = sc.card_type_id
WHERE r.line_id = @line_id
  AND r.route_id = @route_id
  AND @from_at < @to_at
GROUP BY
    r.line_id,
    l.name,
    r.route_id,
    r.route_type,
    r.is_outbound;