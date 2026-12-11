select 
    zip_code,
    borough,
    zone_name,
    is_airport_zone
from {{ ref('taxi_zones')}}