-- Query Level: 簡單 (Simple)
-- NULL 表示不限制該條件。
SET @license_plate   = NULL;  -- 例如 'ABC-1234'，請換成資料庫中的車牌
SET @powertrain_type = NULL;  -- 'electric'、'gasoline'、'diesel'、'hybrid'
SET @is_low_deck     = NULL;  -- 1 = 低地板，0 = 非低地板
SET @vehicle_class   = NULL;  -- 'a' = 甲類，'b' = 乙類，另有 'c'、'd'

SELECT
    b.bus_id,
    b.license_plate,
    bb.name AS brand_name,
    bm.bus_model_id,
    bm.powertrain_type,
    CASE
        WHEN bm.is_low_deck = 1 THEN '低地板'
        ELSE '非低地板'
    END AS floor_type,
    bm.vehicle_class,
    bm.seating_capacity,
    bm.standing_capacity
FROM buses AS b
JOIN bus_models AS bm ON bm.bus_model_id = b.bus_model_id
JOIN bus_brands AS bb ON bb.bus_brand_id = bm.bus_brand_id
WHERE (@license_plate IS NULL OR b.license_plate = @license_plate)
  AND (@powertrain_type IS NULL OR bm.powertrain_type = @powertrain_type)
  AND (@is_low_deck IS NULL OR bm.is_low_deck = @is_low_deck)
  AND (@vehicle_class IS NULL OR bm.vehicle_class = @vehicle_class)
ORDER BY b.license_plate, b.bus_id;