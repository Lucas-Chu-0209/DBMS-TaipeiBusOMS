-- =============================================================================
-- Taipei Bus Transit DBMS — MySQL 9.7.4 Initialization Schema
-- =============================================================================
-- Notes:
--   1. Designed for MySQL 9.7.4. Because MySQL does not have a native `uuid`
--      column type, the 11 `uuid` columns from `raw_original_schema.sql` are
--      stored as human-readable `char(36)` (36-char hyphenated UUID strings).
--   2. Uses UTF-8 (`utf8mb4` / `utf8mb4_0900_ai_ci`) so Traditional Chinese
--      Taipei station and route names store and sort cleanly.
--   3. Nullable `timestamp` columns in `driver_shifts` and `trips` explicitly
--      declare `NULL DEFAULT NULL` so unclosed shifts/active trips stay NULL.
--   4. `lines` is a reserved SQL keyword in MySQL and must ALWAYS be wrapped
--      in backticks (`lines`).
-- =============================================================================

SET NAMES utf8mb4;

CREATE TABLE `companies` (
  `company_id` int PRIMARY KEY AUTO_INCREMENT,
  `name` varchar(150) NOT NULL,
  `owner_name` varchar(50) NOT NULL,
  `city` ENUM ('taipei', 'newtaipei', 'keelung') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `buses` (
  `bus_id` char(36) PRIMARY KEY,
  `company_id` int NOT NULL,
  `bus_model_id` char(36) NOT NULL,
  `license_plate` varchar(10)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `drivers` (
  `driver_id` char(36) PRIMARY KEY,
  `company_id` int NOT NULL,
  `name` varchar(50) NOT NULL,
  `national_id` varchar(10) UNIQUE NOT NULL,
  `hire_date` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `driver_shifts` (
  `driver_id` char(36) NOT NULL,
  `driver_shift_id` int NOT NULL,
  `scheduled_clock_in_time` timestamp NULL DEFAULT NULL,
  `scheduled_clock_out_time` timestamp NULL DEFAULT NULL,
  `clock_in_time` timestamp NULL DEFAULT NULL,
  `clock_out_time` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`driver_id`, `driver_shift_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `lines` (
  `line_id` int PRIMARY KEY AUTO_INCREMENT,
  `name` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `routes` (
  `line_id` int NOT NULL,
  `route_id` int NOT NULL,
  `company_id` int NOT NULL,
  `route_type` ENUM ('main', 'shuttle', 'express', 'detour') NOT NULL,
  `buffer_start_stop_order_id` int,
  `buffer_end_stop_order_id` int,
  `is_outbound` bool NOT NULL,
  PRIMARY KEY (`line_id`, `route_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `stations` (
  `station_id` int PRIMARY KEY AUTO_INCREMENT,
  `name` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `stops` (
  `station_id` int NOT NULL,
  `stop_id` int NOT NULL,
  `longitude` decimal(10,6) NOT NULL,
  `latitude` decimal(10,6) NOT NULL,
  PRIMARY KEY (`station_id`, `stop_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `route_stop_orders` (
  `line_id` int NOT NULL,
  `route_id` int NOT NULL,
  `stop_order` int NOT NULL,
  `station_id` int NOT NULL,
  `stop_id` int NOT NULL,
  PRIMARY KEY (`line_id`, `route_id`, `stop_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `trips` (
  `trip_id` int PRIMARY KEY AUTO_INCREMENT,
  `line_id` int NOT NULL,
  `route_id` int NOT NULL,
  `bus_id` char(36) NOT NULL,
  `driver_id` char(36) NOT NULL,
  `driver_shift_id` int NOT NULL,
  `scheduled_start_time` timestamp NULL DEFAULT NULL,
  `scheduled_end_time` timestamp NULL DEFAULT NULL,
  `actual_start_time` timestamp NULL DEFAULT NULL,
  `actual_end_time` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `smart_card_types` (
  `card_type_id` int PRIMARY KEY AUTO_INCREMENT,
  `identity_type` varchar(10) NOT NULL,
  `base_fare` decimal(10,2) NOT NULL,
  `issuer_name` varchar(150) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `smart_card` (
  `card_id` char(36) PRIMARY KEY,
  `card_type_id` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `passenger_rides` (
  `ride_id` int PRIMARY KEY AUTO_INCREMENT,
  `card_id` char(36) NOT NULL,
  `trip_id` int NOT NULL,
  `line_id` int NOT NULL,
  `route_id` int NOT NULL,
  `board_stop_order` int NOT NULL,
  `alight_stop_order` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `bus_models` (
  `bus_model_id` char(36) PRIMARY KEY,
  `bus_brand_id` char(36) NOT NULL,
  `allow_highway` bool NOT NULL,
  `allow_elevated_road` bool NOT NULL,
  `height_metres` decimal(4,2) NOT NULL,
  `width_metres` decimal(4,2) NOT NULL,
  `length_metres` decimal(4,2) NOT NULL,
  `is_low_deck` bool NOT NULL,
  `standing_capacity` int NOT NULL,
  `seating_capacity` int NOT NULL,
  `powertrain_type` ENUM ('gasoline', 'diesel', 'hybrid', 'electric') NOT NULL,
  `vehicle_class` ENUM ('a', 'b', 'c', 'd') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `bus_brands` (
  `bus_brand_id` char(36) PRIMARY KEY,
  `name` varchar(150) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `passenger_complaints` (
  `complaint_id` int PRIMARY KEY AUTO_INCREMENT,
  `trip_id` int NOT NULL,
  `content` text NOT NULL,
  `status` ENUM ('pending', 'investigating', 'resolved', 'dismissed') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `accident_records` (
  `accident_id` int PRIMARY KEY AUTO_INCREMENT,
  `trip_id` int NOT NULL,
  `description` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `driver_violations` (
  `violation_id` int PRIMARY KEY AUTO_INCREMENT,
  `trip_id` int NOT NULL,
  `description` text NOT NULL,
  `penalty_points` int NOT NULL,
  `fine_amount` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `bus_locations` (
  `trip_id` int NOT NULL,
  `location_id` int NOT NULL,
  `time` timestamp NOT NULL,
  `longitude` decimal(10,6) NOT NULL,
  `latitude` decimal(10,6) NOT NULL,
  `heading_degree` decimal(5,2) NOT NULL,
  PRIMARY KEY (`trip_id`, `location_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `bus_arrivals` (
  `trip_id` int NOT NULL,
  `line_id` int NOT NULL,
  `route_id` int NOT NULL,
  `stop_order` int NOT NULL,
  `time` timestamp NOT NULL,
  PRIMARY KEY (`trip_id`, `stop_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Supporting composite unique indexes for multi-column foreign keys
CREATE UNIQUE INDEX `routes_index_0` ON `routes` (`line_id`, `route_id`, `buffer_start_stop_order_id`);

CREATE UNIQUE INDEX `routes_index_1` ON `routes` (`line_id`, `route_id`, `buffer_end_stop_order_id`);

CREATE UNIQUE INDEX `trips_index_2` ON `trips` (`trip_id`, `line_id`, `route_id`);

-- Foreign Key Constraints (26 total)
ALTER TABLE `bus_models` ADD FOREIGN KEY (`bus_brand_id`) REFERENCES `bus_brands` (`bus_brand_id`) ON DELETE RESTRICT;

ALTER TABLE `buses` ADD FOREIGN KEY (`bus_model_id`) REFERENCES `bus_models` (`bus_model_id`) ON DELETE RESTRICT;

ALTER TABLE `buses` ADD FOREIGN KEY (`company_id`) REFERENCES `companies` (`company_id`) ON DELETE RESTRICT;

ALTER TABLE `drivers` ADD FOREIGN KEY (`company_id`) REFERENCES `companies` (`company_id`) ON DELETE RESTRICT;

ALTER TABLE `driver_shifts` ADD FOREIGN KEY (`driver_id`) REFERENCES `drivers` (`driver_id`) ON DELETE RESTRICT;

ALTER TABLE `trips` ADD FOREIGN KEY (`driver_id`, `driver_shift_id`) REFERENCES `driver_shifts` (`driver_id`, `driver_shift_id`) ON DELETE RESTRICT;

ALTER TABLE `stops` ADD FOREIGN KEY (`station_id`) REFERENCES `stations` (`station_id`) ON DELETE RESTRICT;

ALTER TABLE `smart_card` ADD FOREIGN KEY (`card_type_id`) REFERENCES `smart_card_types` (`card_type_id`) ON DELETE RESTRICT;

ALTER TABLE `routes` ADD FOREIGN KEY (`line_id`) REFERENCES `lines` (`line_id`) ON DELETE RESTRICT;

ALTER TABLE `routes` ADD FOREIGN KEY (`company_id`) REFERENCES `companies` (`company_id`) ON DELETE RESTRICT;

ALTER TABLE `route_stop_orders` ADD FOREIGN KEY (`line_id`, `route_id`) REFERENCES `routes` (`line_id`, `route_id`) ON DELETE RESTRICT;

ALTER TABLE `route_stop_orders` ADD FOREIGN KEY (`station_id`, `stop_id`) REFERENCES `stops` (`station_id`, `stop_id`) ON DELETE RESTRICT;

ALTER TABLE `routes` ADD FOREIGN KEY (`line_id`, `route_id`, `buffer_start_stop_order_id`) REFERENCES `route_stop_orders` (`line_id`, `route_id`, `stop_order`) ON DELETE RESTRICT;

ALTER TABLE `routes` ADD FOREIGN KEY (`line_id`, `route_id`, `buffer_end_stop_order_id`) REFERENCES `route_stop_orders` (`line_id`, `route_id`, `stop_order`) ON DELETE RESTRICT;

ALTER TABLE `trips` ADD FOREIGN KEY (`line_id`, `route_id`) REFERENCES `routes` (`line_id`, `route_id`) ON DELETE RESTRICT;

ALTER TABLE `passenger_rides` ADD FOREIGN KEY (`card_id`) REFERENCES `smart_card` (`card_id`) ON DELETE RESTRICT;

ALTER TABLE `trips` ADD FOREIGN KEY (`bus_id`) REFERENCES `buses` (`bus_id`) ON DELETE RESTRICT;

ALTER TABLE `bus_locations` ADD FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE RESTRICT;

ALTER TABLE `passenger_rides` ADD FOREIGN KEY (`line_id`, `route_id`, `board_stop_order`) REFERENCES `route_stop_orders` (`line_id`, `route_id`, `stop_order`) ON DELETE RESTRICT;

ALTER TABLE `passenger_rides` ADD FOREIGN KEY (`line_id`, `route_id`, `alight_stop_order`) REFERENCES `route_stop_orders` (`line_id`, `route_id`, `stop_order`) ON DELETE RESTRICT;

ALTER TABLE `passenger_rides` ADD FOREIGN KEY (`trip_id`, `line_id`, `route_id`) REFERENCES `trips` (`trip_id`, `line_id`, `route_id`) ON DELETE RESTRICT;

ALTER TABLE `bus_arrivals` ADD FOREIGN KEY (`trip_id`, `line_id`, `route_id`) REFERENCES `trips` (`trip_id`, `line_id`, `route_id`) ON DELETE RESTRICT;

ALTER TABLE `bus_arrivals` ADD FOREIGN KEY (`line_id`, `route_id`, `stop_order`) REFERENCES `route_stop_orders` (`line_id`, `route_id`, `stop_order`) ON DELETE RESTRICT;

ALTER TABLE `passenger_complaints` ADD FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE RESTRICT;

ALTER TABLE `driver_violations` ADD FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE RESTRICT;

ALTER TABLE `accident_records` ADD FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE RESTRICT;
