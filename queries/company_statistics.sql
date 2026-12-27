-- Query Level: 進階 (Advanced)
-- Query: Company Statistics
-- Purpose: 查詢最近七天內各客運公司的事故率、載客數與違規率
-- Input: time_start, time_end

USE taipei_bus_db;

SET @time_start = NOW() - INTERVAL 7 DAY;
SET @time_end = NOW();

WITH filtered_trips AS (
    SELECT
        t.trip_id,
        r.company_id

    FROM trips t

    JOIN routes r
        ON t.line_id = r.line_id
        AND t.route_id = r.route_id

    WHERE t.actual_start_time >= @time_start
      AND t.actual_start_time < @time_end
),

accident_counts AS (
    SELECT
        trip_id,
        COUNT(accident_id) AS accident_count

    FROM accident_records

    GROUP BY trip_id
),

passenger_counts AS (
    SELECT
        trip_id,
        COUNT(ride_id) AS passenger_count

    FROM passenger_rides

    GROUP BY trip_id
),

violation_counts AS (
    SELECT
        trip_id,
        COUNT(violation_id) AS violation_count

    FROM driver_violations

    GROUP BY trip_id
)

SELECT
    c.company_id,
    c.name,

    COALESCE(
        ROUND(
            SUM(COALESCE(ac.accident_count, 0))
            * 100.0
            / NULLIF(COUNT(ft.trip_id), 0),
            2
        ),
        0
    ) AS accident_rate,

    COALESCE(
        SUM(COALESCE(pc.passenger_count, 0)),
        0
    ) AS passenger_count,

    COALESCE(
        ROUND(
            SUM(COALESCE(vc.violation_count, 0))
            * 100.0
            / NULLIF(COUNT(ft.trip_id), 0),
            2
        ),
        0
    ) AS violation_rate

FROM companies c

LEFT JOIN filtered_trips ft
    ON c.company_id = ft.company_id

LEFT JOIN accident_counts ac
    ON ft.trip_id = ac.trip_id

LEFT JOIN passenger_counts pc
    ON ft.trip_id = pc.trip_id

LEFT JOIN violation_counts vc
    ON ft.trip_id = vc.trip_id

GROUP BY
    c.company_id,
    c.name

ORDER BY
    c.company_id;
