{{ config(materialized='view') }}

SELECT 
    pickup_date as date_key,
    COUNT(*) as trip_count,
    ROUND(AVG(fare_amount), 2) as avg_fare_amount,
    ROUND(AVG(total_amount), 2) as avg_total_amount,
    ROUND(AVG(trip_distance), 2) as avg_trip_distance,
    ROUND(AVG(trip_duration_minutes), 2) as avg_trip_duration_minutes,
    ROUND(AVG(passenger_count), 2) as avg_passenger_count,
    
    -- Revenue metrics
    ROUND(SUM(fare_amount), 2) as total_fare_revenue,
    ROUND(SUM(total_amount), 2) as total_revenue,
    
    -- Time-based analysis
    ROUND(AVG(CASE WHEN pickup_hour BETWEEN 7 AND 9 THEN 1.0 ELSE 0.0 END), 3) as morning_rush_pct,
    ROUND(AVG(CASE WHEN pickup_hour BETWEEN 17 AND 19 THEN 1.0 ELSE 0.0 END), 3) as evening_rush_pct,
    ROUND(AVG(CASE WHEN pickup_day_of_week IN (1, 7) THEN 1.0 ELSE 0.0 END), 3) as weekend_pct,
    
    -- Distance categories
    ROUND(AVG(CASE WHEN trip_distance <= 2 THEN 1.0 ELSE 0.0 END), 3) as short_trip_pct,
    ROUND(AVG(CASE WHEN trip_distance > 10 THEN 1.0 ELSE 0.0 END), 3) as long_trip_pct

FROM {{ ref('nyc_taxi_clean') }}

GROUP BY pickup_date
ORDER BY pickup_date