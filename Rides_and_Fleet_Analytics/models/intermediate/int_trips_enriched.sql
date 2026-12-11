WITH trips AS (
    SELECT *
    FROM {{ ref('stg_nyc_taxi_trips') }}
    WHERE trip_id IS NOT NULL
    -- 1. Deduplicate incoming micro-batch trips, keeping the latest ingested record
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY trip_id
        ORDER BY ingested_at DESC, pickup_at DESC
    ) = 1
),

drivers AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY driver_id
            ORDER BY dbt_valid_from ASC
        ) AS version_num
    FROM {{ ref('snap_drivers') }}
    -- 2. Guard against duplicate snapshot intervals with the same valid_from
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY driver_id, dbt_valid_from
        ORDER BY dbt_updated_at DESC
    ) = 1
),

taxi_zones AS (
    SELECT *
    FROM {{ ref('taxi_zones') }}
    WHERE zip_code IS NOT NULL
    -- 3. Ensure 1 row per zip_code so zone joins never fan out trips
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY zip_code
        ORDER BY zone_name ASC
    ) = 1
),

enriched AS (
    SELECT
        t.trip_id,
        t.driver_id,
        COALESCE(d.vehicle_type, 'Unknown') AS vehicle_type_at_trip,
        t.pickup_at,
        t.dropoff_at,
        {{ calculate_duration_minutes('t.pickup_at', 't.dropoff_at') }} AS trip_duration_minutes,
        t.trip_distance_miles,
        t.fare_amount,
        t.pickup_zip_code,
        COALESCE(pz.borough, 'Unknown') AS pickup_city,
        COALESCE(pz.zone_name, 'Other NYC Zone') AS pickup_zone,
        COALESCE(pz.is_airport_zone, FALSE) AS is_airport_pickup,
        t.dropoff_zip_code,
        COALESCE(dz.borough, 'Unknown') AS dropoff_city,
        t.ingested_at
    FROM trips t
    LEFT JOIN taxi_zones pz
        ON t.pickup_zip_code = pz.zip_code
    LEFT JOIN taxi_zones dz
        ON t.dropoff_zip_code = dz.zip_code
    LEFT JOIN drivers d
        ON t.driver_id = d.driver_id
        AND (
            -- Standard SCD2 interval match
            (
                t.pickup_at >= d.dbt_valid_from
                AND t.pickup_at < COALESCE(d.dbt_valid_to, TIMESTAMP('9999-12-31 23:59:59'))
            )
            -- Backfill fallback: only apply version 1 when pickup_at is strictly earlier than version 1's start
            OR (
                d.version_num = 1
                AND t.pickup_at < d.dbt_valid_from
            )
        )
    -- 4. Final safety net guaranteeing strictly 1 output row per trip_id
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY t.trip_id
        ORDER BY d.dbt_valid_from DESC NULLS LAST
    ) = 1
)

SELECT
    *,
    {{ calculate_avg_speed_mph('trip_distance_miles', 'trip_duration_minutes') }} AS avg_speed_mph,
    {{ flag_telemetry_anomaly(
        calculate_avg_speed_mph('trip_distance_miles', 'trip_duration_minutes'),
        'fare_amount',
        'trip_distance_miles'
    ) }} AS telemetry_status
FROM enriched