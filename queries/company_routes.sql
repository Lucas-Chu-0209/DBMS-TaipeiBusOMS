-- Query Level: 簡單 (Simple)
-- Query 04: Company Routes
-- Purpose: Retrieve all bus lines operated by
--          a specific bus company.
-- Input: company_id
-- Output: line_id, name

USE taipei_bus_db;

SET @company_id = 1;

SELECT DISTINCT
    l.line_id,
    l.name
FROM `lines` l
JOIN routes r
    ON l.line_id = r.line_id
WHERE r.company_id = @company_id
ORDER BY l.line_id;
