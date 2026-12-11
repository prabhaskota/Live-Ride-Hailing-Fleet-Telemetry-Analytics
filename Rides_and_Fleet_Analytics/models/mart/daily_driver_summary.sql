select 
DATE(pickup_at) AS trip_date,
    driver_id,
    COUNT(trip_id) AS total_trips,
    ROUND(SUM(fare_amount), 2) AS total_revenue,
    {{ pivot_borough_revenue('pickup_city', 'fare_amount') }}
FROM {{ ref('fct_trips') }}
GROUP BY 1, 2