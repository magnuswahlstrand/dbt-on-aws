{{ config(materialized='view') }}

SELECT 
    VendorID,
    CAST(tpep_pickup_datetime as TIMESTAMP) as pickup_datetime,
    CAST(tpep_dropoff_datetime as TIMESTAMP) as dropoff_datetime,
    CAST(passenger_count as INT) as passenger_count,
    CAST(trip_distance as DOUBLE) as trip_distance,
    CAST(fare_amount as DOUBLE) as fare_amount,
    CAST(total_amount as DOUBLE) as total_amount,
    
    -- Calculate trip duration in minutes
    CAST((unix_timestamp(tpep_dropoff_datetime) - unix_timestamp(tpep_pickup_datetime)) / 60.0 as DOUBLE) as trip_duration_minutes,
    
    -- Extract date components for partitioning/analysis
    DATE(tpep_pickup_datetime) as pickup_date,
    HOUR(tpep_pickup_datetime) as pickup_hour,
    CAST(DATE_FORMAT(tpep_pickup_datetime, 'u') as INT) as pickup_day_of_week

FROM {{ ref('nyc_taxi_raw') }}

WHERE 
    -- Data quality filters
    fare_amount > 0 
    AND fare_amount < 1000  -- Remove extreme outliers
    AND total_amount > 0
    AND total_amount < 1000
    AND trip_distance > 0
    AND trip_distance < 100  -- Remove extreme outliers
    AND passenger_count BETWEEN 1 AND 6
    AND tpep_pickup_datetime < tpep_dropoff_datetime  -- Valid trip times
    AND tpep_pickup_datetime IS NOT NULL
    AND tpep_dropoff_datetime IS NOT NULL