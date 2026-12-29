CREATE TABLE IF NOT EXISTS routes (
    route_id VARCHAR(100) PRIMARY KEY,
    agency_id VARCHAR(100),
    route_short_name TEXT,
    route_long_name TEXT,
    route_desc TEXT,
    route_type INTEGER,
    route_url TEXT,
    route_color VARCHAR(6),
    route_text_color VARCHAR(6)
);

CREATE TABLE IF NOT EXISTS trips (
    route_id VARCHAR(100),
    service_id VARCHAR(100),
    trip_id VARCHAR(100) PRIMARY KEY,
    trip_headsign TEXT,
    direction_id INTEGER,
    shape_id VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS stop_times (
    trip_id VARCHAR(100),
    arrival_time VARCHAR(20),
    departure_time VARCHAR(20),
    stop_id VARCHAR(100),
    stop_sequence INTEGER,
    PRIMARY KEY (trip_id, stop_sequence)
);

CREATE TABLE IF NOT EXISTS shapes (
    shape_id VARCHAR(100),
    shape_pt_lat DOUBLE PRECISION,
    shape_pt_lon DOUBLE PRECISION,
    shape_pt_sequence INTEGER,
    PRIMARY KEY (shape_id, shape_pt_sequence)
);

CREATE TABLE IF NOT EXISTS calendar (
    service_id VARCHAR(100) PRIMARY KEY,
    monday INTEGER,
    tuesday INTEGER,
    wednesday INTEGER,
    thursday INTEGER,
    friday INTEGER,
    saturday INTEGER,
    sunday INTEGER,
    start_date VARCHAR(8),
    end_date VARCHAR(8)
);

CREATE TABLE IF NOT EXISTS agency (
    agency_id VARCHAR(100) PRIMARY KEY,
    agency_name TEXT,
    agency_url TEXT,
    agency_timezone TEXT,
    agency_lang TEXT,
    agency_phone TEXT,
    agency_fare_url TEXT
);

CREATE TABLE IF NOT EXISTS frequencies (
    trip_id VARCHAR(100),
    start_time VARCHAR(20),
    end_time VARCHAR(20),
    headway_secs INTEGER
);

CREATE TABLE IF NOT EXISTS feed_info (
    feed_publisher_name TEXT,
    feed_publisher_url TEXT,
    feed_lang VARCHAR(10),
    feed_start_date VARCHAR(8),
    feed_end_date VARCHAR(8),
    feed_version TEXT
);
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
AND table_type = 'BASE TABLE'
ORDER BY table_name;

-- Stops: add 8 missing columns
ALTER TABLE stops
ADD COLUMN IF NOT EXISTS stop_code TEXT,
ADD COLUMN IF NOT EXISTS stop_desc TEXT,
ADD COLUMN IF NOT EXISTS zone_id TEXT,
ADD COLUMN IF NOT EXISTS stop_url TEXT,
ADD COLUMN IF NOT EXISTS location_type INTEGER,
ADD COLUMN IF NOT EXISTS parent_station TEXT,
ADD COLUMN IF NOT EXISTS stop_timezone TEXT,
ADD COLUMN IF NOT EXISTS wheelchair_boarding INTEGER;

-- Stop Times: add timepoint
ALTER TABLE stop_times
ADD COLUMN IF NOT EXISTS timepoint INTEGER;

-- Agency: add agency_email
ALTER TABLE agency
ADD COLUMN IF NOT EXISTS agency_email TEXT;

-- Feed Info: add 3 missing columns
ALTER TABLE feed_info
ADD COLUMN IF NOT EXISTS default_lang VARCHAR(10),
ADD COLUMN IF NOT EXISTS feed_contact_email TEXT,
ADD COLUMN IF NOT EXISTS feed_contact_url TEXT;
SELECT
    'stops' AS table_name, COUNT(*) AS total_records FROM stops
UNION ALL
SELECT 'routes', COUNT(*) FROM routes
UNION ALL
SELECT 'trips', COUNT(*) FROM trips
UNION ALL
SELECT 'stop_times', COUNT(*) FROM stop_times
UNION ALL
SELECT 'shapes', COUNT(*) FROM shapes
UNION ALL
SELECT 'calendar', COUNT(*) FROM calendar
UNION ALL
SELECT 'agency', COUNT(*) FROM agency
UNION ALL
SELECT 'frequencies', COUNT(*) FROM frequencies
UNION ALL
SELECT 'feed_info', COUNT(*) FROM feed_info;
SELECT 'stops' AS table_name, COUNT(*) FROM stops
UNION ALL
SELECT 'routes', COUNT(*) FROM routes
UNION ALL
SELECT 'trips', COUNT(*) FROM trips
UNION ALL
SELECT 'stop_times', COUNT(*) FROM stop_times;
SELECT 'calendar' AS table_name, COUNT(*) FROM calendar
UNION ALL
SELECT 'agency', COUNT(*) FROM agency
UNION ALL
SELECT 'frequencies', COUNT(*) FROM frequencies
UNION ALL
SELECT 'feed_info', COUNT(*) FROM feed_info;

SELECT
    column_name,
    data_type,
    character_maximum_length
FROM information_schema.columns
WHERE table_name = 'calendar'
AND table_schema = 'public'
ORDER BY ordinal_position;

ALTER TABLE calendar
ALTER COLUMN start_date TYPE DATE
USING start_date::DATE;

ALTER TABLE calendar
ALTER COLUMN end_date TYPE DATE
USING end_date::DATE;

SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'calendar'
AND column_name IN ('start_date', 'end_date');
SELECT * FROM calendar;


SELECT COUNT(*) FROM agency;

SELECT COUNT(*) FROM frequencies;

SELECT COUNT(*) FROM feed_info;

SELECT 'stops' AS table_name, COUNT(*) AS total_records FROM stops
UNION ALL SELECT 'routes', COUNT(*) FROM routes
UNION ALL SELECT 'trips', COUNT(*) FROM trips
UNION ALL SELECT 'stop_times', COUNT(*) FROM stop_times
UNION ALL SELECT 'shapes', COUNT(*) FROM shapes
UNION ALL SELECT 'calendar', COUNT(*) FROM calendar
UNION ALL SELECT 'agency', COUNT(*) FROM agency
UNION ALL SELECT 'frequencies', COUNT(*) FROM frequencies
UNION ALL SELECT 'feed_info', COUNT(*) FROM feed_info;

--View the total number of records in each table
SELECT 'Stops' AS dataset, COUNT(*) AS total_records FROM stops
UNION ALL
SELECT 'Routes', COUNT(*) FROM routes
UNION ALL
SELECT 'Trips', COUNT(*) FROM trips
UNION ALL
SELECT 'Stop Times', COUNT(*) FROM stop_times
UNION ALL
SELECT 'Shapes', COUNT(*) FROM shapes
UNION ALL
SELECT 'Calendar', COUNT(*) FROM calendar
UNION ALL
SELECT 'Agency', COUNT(*) FROM agency
UNION ALL
SELECT 'Frequencies', COUNT(*) FROM frequencies
UNION ALL
SELECT 'Feed Info', COUNT(*) FROM feed_info;

-- Count routes by transport mode
SELECT
    route_type,
    CASE
        WHEN route_type = 3 THEN 'Bus'
        WHEN route_type = 4 THEN 'Ferry'
        ELSE 'Other'
    END AS transport_mode,
    COUNT(*) AS total_routes
FROM routes
GROUP BY route_type
ORDER BY total_routes DESC;

--Calculate trips by transport mode
SELECT
    r.route_type,
    CASE
        WHEN r.route_type = 3 THEN 'Bus'
        WHEN r.route_type = 4 THEN 'Ferry'
        ELSE 'Other'
    END AS transport_mode,
    COUNT(t.trip_id) AS total_trips
FROM routes r
JOIN trips t
    ON r.route_id = t.route_id
GROUP BY r.route_type
ORDER BY total_trips DESC;

--Top 10 routes by number of trips
SELECT
    r.route_id,
    r.route_long_name,
    COUNT(t.trip_id) AS total_trips
FROM routes r
JOIN trips t
    ON r.route_id = t.route_id
GROUP BY
    r.route_id,
    r.route_long_name
ORDER BY total_trips DESC
LIMIT 10;

--Count unique stops served by each route
SELECT
    r.route_id,
    r.route_long_name,
    COUNT(DISTINCT st.stop_id) AS unique_stops
FROM routes r
JOIN trips t
    ON r.route_id = t.route_id
JOIN stop_times st
    ON t.trip_id = st.trip_id
GROUP BY
    r.route_id,
    r.route_long_name
ORDER BY unique_stops DESC
LIMIT 10;

--Top 10 stops by scheduled visits
SELECT
    s.stop_id,
    s.stop_name,
    COUNT(st.trip_id) AS total_scheduled_visits
FROM stops s
JOIN stop_times st
    ON s.stop_id = st.stop_id
GROUP BY
    s.stop_id,
    s.stop_name
ORDER BY total_scheduled_visits DESC
LIMIT 10;

--Count trips by direction
SELECT
    direction_id,
    CASE
        WHEN direction_id = 0 THEN 'Outbound'
        WHEN direction_id = 1 THEN 'Inbound'
        ELSE 'Unknown'
    END AS trip_direction,
    COUNT(*) AS total_trips
FROM trips
GROUP BY direction_id
ORDER BY direction_id;

--Top 10 routes by total scheduled stop records
SELECT
    r.route_id,
    r.route_long_name,
    COUNT(st.stop_id) AS total_stop_records
FROM routes r
JOIN trips t
    ON r.route_id = t.route_id
JOIN stop_times st
    ON t.trip_id = st.trip_id
GROUP BY
    r.route_id,
    r.route_long_name
ORDER BY total_stop_records DESC
LIMIT 10;

--Routes by agency
SELECT
    a.agency_name,
    COUNT(r.route_id) AS total_routes
FROM agency a
JOIN routes r
    ON a.agency_id = r.agency_id
GROUP BY a.agency_name
ORDER BY total_routes DESC;

--Trips by agency
SELECT
    a.agency_name,
    COUNT(t.trip_id) AS total_trips
FROM agency a
JOIN routes r
    ON a.agency_id = r.agency_id
JOIN trips t
    ON r.route_id = t.route_id
GROUP BY a.agency_name
ORDER BY total_trips DESC;

--Weekly service availability
SELECT
    service_id,
    monday,
    tuesday,
    wednesday,
    thursday,
    friday,
    saturday,
    sunday
FROM calendar;

--Scheduled stop records by hour
SELECT
    SPLIT_PART(arrival_time, ':', 1)::INTEGER AS scheduled_hour,
    COUNT(*) AS total_scheduled_stops
FROM stop_times
GROUP BY scheduled_hour
ORDER BY total_scheduled_stops DESC;

--Stops served by the highest number of unique trips
SELECT
    s.stop_id,
    s.stop_name,
    COUNT(DISTINCT st.trip_id) AS unique_trips
FROM stops s
JOIN stop_times st
    ON s.stop_id = st.stop_id
GROUP BY s.stop_id, s.stop_name
ORDER BY unique_trips DESC
LIMIT 10;

-- Top 10 trips by number of stops
SELECT
    trip_id,
    COUNT(stop_id) AS total_stops
FROM stop_times
GROUP BY trip_id
ORDER BY total_stops DESC
LIMIT 10;

-- Average trips per route by transport mode
WITH route_trip_counts AS (
    SELECT
        r.route_id,
        r.route_type,
        COUNT(t.trip_id) AS total_trips
    FROM routes r
    LEFT JOIN trips t
        ON r.route_id = t.route_id
    GROUP BY r.route_id, r.route_type
)
SELECT
    CASE
        WHEN route_type = 3 THEN 'Bus'
        WHEN route_type = 4 THEN 'Ferry'
        ELSE 'Other'
    END AS transport_mode,
    ROUND(AVG(total_trips), 2) AS average_trips_per_route
FROM route_trip_counts
GROUP BY route_type
ORDER BY average_trips_per_route DESC;

-- Stops without scheduled service
SELECT
    s.stop_id,
    s.stop_name
FROM stops s
WHERE NOT EXISTS (
    SELECT 1
    FROM stop_times st
    WHERE st.stop_id = s.stop_id
);

-- Route coverage ranking
SELECT
    r.route_id,
    r.route_long_name,
    COUNT(DISTINCT st.stop_id) AS unique_stops
FROM routes r
JOIN trips t
    ON r.route_id = t.route_id
JOIN stop_times st
    ON t.trip_id = st.trip_id
GROUP BY r.route_id, r.route_long_name
ORDER BY unique_stops DESC;

-- Direction-wise trip count by route
SELECT
    r.route_id,
    r.route_long_name,
    t.direction_id,
    COUNT(t.trip_id) AS total_trips
FROM routes r
JOIN trips t
    ON r.route_id = t.route_id
GROUP BY
    r.route_id,
    r.route_long_name,
    t.direction_id
ORDER BY r.route_id, t.direction_id;

-- Top 10 busiest routes using CTE
WITH route_activity AS (
    SELECT
        r.route_id,
        r.route_long_name,
        COUNT(t.trip_id) AS total_trips
    FROM routes r
    JOIN trips t
        ON r.route_id = t.route_id
    GROUP BY r.route_id, r.route_long_name
)
SELECT *
FROM route_activity
ORDER BY total_trips DESC
LIMIT 10;

-- Rank routes using a window function
WITH route_activity AS (
    SELECT
        r.route_id,
        r.route_long_name,
        r.route_type,
        COUNT(t.trip_id) AS total_trips
    FROM routes r
    JOIN trips t
        ON r.route_id = t.route_id
    GROUP BY
        r.route_id,
        r.route_long_name,
        r.route_type
)
SELECT
    route_id,
    route_long_name,
    CASE
        WHEN route_type = 3 THEN 'Bus'
        WHEN route_type = 4 THEN 'Ferry'
        ELSE 'Other'
    END AS transport_mode,
    total_trips,
    RANK() OVER (
        PARTITION BY route_type
        ORDER BY total_trips DESC
    ) AS route_rank
FROM route_activity
ORDER BY route_type, route_rank;