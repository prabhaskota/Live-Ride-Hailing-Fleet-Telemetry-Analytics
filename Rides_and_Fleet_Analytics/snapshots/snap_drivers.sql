{% snapshot snap_drivers %}

{{
    config(
        target_schema='raw_data_landing',
        unique_key='driver_id',
         strategy='timestamp',
        updated_at='updated_at',
        invalidate_hard_deletes= True
    )
}}

SELECT  
    driver_id,
    vehicle_type,
    home_borough,
    driver_status,
    updated_at
FROM {{ source('raw', 'drivers') }}

{% endsnapshot %}




