{{
    config (
       materialized='incremental',
        target_schema='raw_data_landing',
        unique_key='trip_id',
        incremental_strategy='merge'
       
    )


}}

select 
trip_id,
driver_id,
vehicle_type_at_trip,
pickup_at,
dropoff_at,
trip_duration_minutes,
trip_distance_miles,
fare_amount,
pickup_zip_code,
pickup_city,
pickup_zone,
is_airport_pickup,
dropoff_zip_code,
dropoff_city,
avg_speed_mph,
telemetry_status,
ingested_at
from {{ ref('int_trips_enriched')}}

{% if is_incremental() %}
where ingested_at >= (SELECT MAX(ingested_at) - INTERVAL 1 HOUR FROM {{ this }})
{% endif %}