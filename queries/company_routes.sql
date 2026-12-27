-- Query Level: 簡單 (Simple)
-- Query 04: Company Lines
-- Purpose: 查詢特定客運公司經營的所有公車路線
-- Input: company_id

USE taipei_bus_db;

-- 設定測試用的客運公司 ID
SET @company_id = 1;

SELECT DISTINCT
    l.line_id,
    l.name

FROM `lines` l

JOIN routes r
    ON l.line_id = r.line_id

WHERE r.company_id = @company_id

ORDER BY
    l.line_id;
