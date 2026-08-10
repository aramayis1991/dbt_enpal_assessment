{% macro mcr_array_length(column) %}
    {{return (adapter.dispatch("mcr_array_length") (column)) }}
{%- endmacro %}

{% macro duckdb__mcr_array_length(column) %}
    array_length({{ column }})
{% endmacro %}


{% macro snowflake__mcr_array_length(column) %}
    array_size({{ column }})
{% endmacro %}
