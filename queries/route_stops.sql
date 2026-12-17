-- Query Level: 簡單 (Simple)
-- Query 02: Route Stops
-- Purpose: Retrieve all bus stops and their locations
--          for a specific bus line.
-- Input: line_id
-- Output: route_id, name, latitude, longitude

USE taipei_bus_db;

SET @line_id = 1;

SELECT
    rso.route_id,
    s.name,
    st.latitude,
    st.longitude
FROM route_stop_orders rso
JOIN stations s
    ON rso.station_id = s.station_id
JOIN stops st
    ON rso.station_id = st.station_id
    AND rso.stop_id = st.stop_id
WHERE rso.line_id = @line_id
ORDER BY rso.route_id, rso.stop_order;
