{{
    config (
       materialized='incremental',
        target_schema='raw_data_landing',
        unique_key='trip_id',
        incremental_strategy='merge'
       
    )


}}

select *
from {{ ref('int_trips_enriched')}}

{% if is_incremental() %}
where ingested_at >= (SELECT MAX(ingested_at) - INTERVAL 1 HOUR FROM {{ this }})
{% endif %}