CREATE TABLE bird_data_clean AS
SELECT
    admin_unit_code,
    plot_name,
    location_type,
    CAST(year AS INT) AS year,
    TO_DATE(date, 'YYYY-MM-DD') AS date,
    CAST(start_time AS TIME),
    CAST(end_time AS TIME),
    observer,
    CAST(visit AS INT),
    interval_length,
    id_method,
    distance,
    CASE 
        WHEN LOWER(flyover_observed) = 'true' THEN TRUE
        ELSE FALSE
    END AS flyover_observed,
    sex,
    common_name,
    scientific_name,
    CASE 
        WHEN acceptedtsn ~ '^[0-9.]+$'
        THEN CAST(acceptedtsn AS FLOAT)
        ELSE NULL
    END AS acceptedtsn,
    aou_code,
    CASE 
        WHEN LOWER(pif_watchlist_status) = 'true' THEN TRUE
        ELSE FALSE
    END AS pif_watchlist_status,
    CASE 
        WHEN LOWER(regional_stewardship_status) = 'true' THEN TRUE
        ELSE FALSE
    END AS regional_stewardship_status,
    CASE 
        WHEN temperature ~ '^[0-9.]+$'
        THEN CAST(temperature AS FLOAT)
        ELSE NULL
    END AS temperature,
    CASE 
        WHEN humidity ~ '^[0-9.]+$'
        THEN CAST(humidity AS FLOAT)
        ELSE NULL
    END AS humidity,
    sky,
    wind,
    disturbance,
    CASE 
        WHEN initial_three_min_cnt ~ '^[0-9]+$'
        THEN CAST(initial_three_min_cnt AS INT)
        ELSE NULL
    END AS initial_three_min_cnt,
    habitat,
    file_source,
    admin_unit_from_file,
    CAST(hour AS INT),
    time_bucket,
    CAST(month AS INT),
    month_name,
    temp_bin,
    humidity_bin
FROM bird_data;



SELECT COUNT(*) FROM bird_data;




/* 1. Species Count by Habitat  */

SELECT Location_Type, COUNT(DISTINCT Scientific_Name) AS species_count
FROM bird_data_clean
GROUP BY Location_Type;



/* 2. Top 10 Species */

SELECT Common_Name, COUNT(*) AS count
FROM bird_data_clean
GROUP BY Common_Name
ORDER BY count DESC
LIMIT 10;



/* 3. At-Risk Species Count */

SELECT Location_Type, COUNT(*) AS at_risk_count
FROM bird_data_clean
WHERE PIF_Watchlist_Status = 'TRUE'
GROUP BY Location_Type;



/* 4. Species Diversity by Habitat */

SELECT location_type,
COUNT(DISTINCT scientific_name) AS species_count
FROM bird_data_clean
GROUP BY location_type
ORDER BY species_count DESC;



/* 5. Monthly Observation Trend */

SELECT month_name,
COUNT(*) AS observations
FROM bird_data_clean
GROUP BY month, month_name
ORDER BY month;



/* 6. Top 10 Most Observed Species */

SELECT common_name,
COUNT(*) AS observation_count
FROM bird_data_clean
GROUP BY common_name
ORDER BY observation_count DESC
LIMIT 10;



/* 7. Early Morning Activity Peak */

SELECT hour,
COUNT(*) AS observations
FROM bird_data_clean
GROUP BY hour
ORDER BY observations DESC;



/* 8. At-Risk Species by Habitat */

SELECT location_type,
COUNT(*) FILTER (WHERE pif_watchlist_status) AS at_risk,
COUNT(*) AS total,
ROUND(COUNT(*) FILTER (WHERE pif_watchlist_status) * 100.0 / COUNT(*), 2) AS at_risk_percentage
FROM bird_data_clean
GROUP BY location_type;




/* 9. Species Richness per Plot */

SELECT plot_name,
COUNT(DISTINCT scientific_name) AS species_richness
FROM bird_data_clean
GROUP BY plot_name
ORDER BY species_richness DESC
LIMIT 10;



/* 10. Environmental Impact (Temperature vs Diversity) */

SELECT temp_bin,
COUNT(DISTINCT scientific_name) AS species_count
FROM bird_data_clean
GROUP BY temp_bin
ORDER BY temp_bin;




/* 11. Observer Bias Analysis */

SELECT observer,COUNT(*) AS total_observations,
COUNT(DISTINCT scientific_name) AS unique_species
FROM bird_data_clean
GROUP BY observer
ORDER BY total_observations DESC;




/* 12. Effort vs Detection */

SELECT visit,
COUNT(DISTINCT scientific_name) AS species_detected
FROM bird_data_clean
GROUP BY visit
ORDER BY visit;




/* 13. Identification Method Efficiency */

SELECT id_method,
COUNT(DISTINCT scientific_name) AS species_detected
FROM bird_data_clean
GROUP BY id_method
ORDER BY species_detected DESC;




/* 14. Flyover Behavior by Habitat */

SELECT location_type,
COUNT(*) FILTER (WHERE flyover_observed) AS flyovers,
COUNT(*) AS total
FROM bird_data_clean
GROUP BY location_type;




/* 15. Species Habitat Preference */

SELECT scientific_name,location_type,
COUNT(*) AS observations
FROM bird_data_clean
GROUP BY scientific_name, location_type
ORDER BY scientific_name, observations DESC;





/* 16. Peak Activity per Species */

SELECT scientific_name,hour,
COUNT(*) AS activity_count,
RANK() OVER (PARTITION BY scientific_name ORDER BY COUNT(*) DESC) AS rank
FROM bird_data_clean
GROUP BY scientific_name, hour





/* 17. Correlation Proxy (Temp + Humidity Impact) */

SELECT temp_bin,humidity_bin,
COUNT(DISTINCT scientific_name) AS species_count
FROM bird_data_clean
GROUP BY temp_bin, humidity_bin
ORDER BY species_count DESC;
