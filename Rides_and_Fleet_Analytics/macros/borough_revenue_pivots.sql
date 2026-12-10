{% macro pivot_borough_revenue (borough_col, amount_col) -%}

{%- set boroughs = ['Manhattan', 'Brooklyn', 'Queens', 'Unknown'] -%}
    {%- for b in boroughs %}
    SUM(CASE WHEN {{ borough_col }} = '{{ b }}' THEN {{ amount_col }} ELSE 0 END) AS {{ b | lower }}_revenue
    {%- if not loop.last %},{% endif %}
    {%- endfor %}
{%- endmacro %}