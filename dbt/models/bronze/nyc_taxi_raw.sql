{{ config(materialized='view') }}

-- For Phase 2 demo: using synthetic taxi data
-- In production, this would reference an external table
SELECT 
    1 as VendorID,
    CAST('2023-01-01 10:30:00' as TIMESTAMP) as tpep_pickup_datetime,
    CAST('2023-01-01 10:45:00' as TIMESTAMP) as tpep_dropoff_datetime,
    2 as passenger_count,
    3.5 as trip_distance,
    12.50 as fare_amount,
    15.30 as total_amount

UNION ALL

SELECT 
    2 as VendorID,
    CAST('2023-01-01 14:20:00' as TIMESTAMP) as tpep_pickup_datetime,
    CAST('2023-01-01 14:40:00' as TIMESTAMP) as tpep_dropoff_datetime,
    1 as passenger_count,
    5.2 as trip_distance,
    18.00 as fare_amount,
    22.80 as total_amount

UNION ALL

SELECT 
    1 as VendorID,
    CAST('2023-01-01 18:15:00' as TIMESTAMP) as tpep_pickup_datetime,
    CAST('2023-01-01 18:35:00' as TIMESTAMP) as tpep_dropoff_datetime,
    3 as passenger_count,
    2.1 as trip_distance,
    8.50 as fare_amount,
    11.30 as total_amount

UNION ALL

SELECT 
    2 as VendorID,
    CAST('2023-01-02 09:10:00' as TIMESTAMP) as tpep_pickup_datetime,
    CAST('2023-01-02 09:30:00' as TIMESTAMP) as tpep_dropoff_datetime,
    1 as passenger_count,
    4.8 as trip_distance,
    16.00 as fare_amount,
    19.60 as total_amount

UNION ALL

SELECT 
    1 as VendorID,
    CAST('2023-01-02 16:45:00' as TIMESTAMP) as tpep_pickup_datetime,
    CAST('2023-01-02 17:10:00' as TIMESTAMP) as tpep_dropoff_datetime,
    2 as passenger_count,
    6.3 as trip_distance,
    22.50 as fare_amount,
    27.30 as total_amount