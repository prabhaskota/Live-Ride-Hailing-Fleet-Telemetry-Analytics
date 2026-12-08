With raw_data as
(
    SELECT  *
    FROM {{ source('raw','taxi_trips') }}

),
renamed as
(

    SELECT 
    {{ dbt_utils.generate_surrogate_key([
        'raw_row_num',
            'driver_id',
            'tpep_pickup_datetime'
    ])}}  AS trip_id,
        raw_row_num,
        driver_id,
        CAST(tpep_pickup_datetime AS TIMESTAMP) AS pickup_at,
        CAST(tpep_dropoff_datetime AS TIMESTAMP) AS dropoff_at,
        CAST(trip_distance AS DOUBLE) AS trip_distance_miles,
        CAST(fare_amount AS DECIMAL(10, 2)) AS fare_amount,
        CAST(pickup_zip AS INT) AS pickup_zip_code,
        CAST(dropoff_zip AS INT) AS dropoff_zip_code,
        CAST(_ingested_at AS TIMESTAMP) AS ingested_at


    FROM raw_data
)

select * from renamed