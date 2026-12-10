{% macro calculate_duration_minutes(start_ts, end_ts) -%}
    ROUND((UNIX_TIMESTAMP({{ end_ts }}) - UNIX_TIMESTAMP({{ start_ts }})) / 60.0, 2)
{%- endmacro %}

{% macro calculate_avg_speed_mph(distance_miles, duration_minutes) -%}
    CASE
        WHEN {{ duration_minutes }} > 0
            THEN ROUND({{ distance_miles }} / ({{ duration_minutes }} / 60.0), 2)
        ELSE 0.0
    END
{%- endmacro %}

{% macro flag_telemetry_anomaly(speed_mph, fare_amount, distance_miles) -%}
    CASE
        WHEN {{ speed_mph }} > 85 THEN 'SPEED_SPIKE'
        WHEN {{ fare_amount }} < 0 THEN 'NEGATIVE_FARE'
        WHEN {{ distance_miles }} = 0 AND {{ fare_amount }} > 10 THEN 'STATIONARY_CHARGE'
        ELSE 'NORMAL'
    END
{%- endmacro %}