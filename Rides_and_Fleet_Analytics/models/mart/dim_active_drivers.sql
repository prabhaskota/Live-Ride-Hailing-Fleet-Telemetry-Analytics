SELECT
    driver_id,
    vehicle_type,
    home_borough AS home_city,
    driver_status,
    dbt_valid_from AS effective_from
FROM {{ ref('snap_drivers') }}
WHERE dbt_valid_to IS NULL