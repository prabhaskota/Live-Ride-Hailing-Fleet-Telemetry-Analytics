select 
    zip_code,
    borough as city,
    zone_name,
    is_airport_zone
from {{ ref('taxi_zones')}}