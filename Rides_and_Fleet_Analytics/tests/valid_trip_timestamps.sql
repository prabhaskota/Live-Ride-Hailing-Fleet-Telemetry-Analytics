
SELECT
    trip_id,
    pickup_at,
    dropoff_at
FROM {{ ref('fct_trips') }}
WHERE dropoff_at < pickup_at