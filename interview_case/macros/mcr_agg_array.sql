{#
    Collapses a 1:N child relation into one array column, dropping NULLs.
    Pass distinct = true to deduplicate (the source system ships duplicate rows).

    Usage:
        {{ mcr_agg_array('utzp_melo', 'agg_utzp_melo', distinct = true) }}
#}

{% macro mcr_agg_array(column, alias, distinct = false) %}

    {%- if distinct -%}
        list_distinct(array_agg({{ column }}) filter (where {{ column }} is not null)) as {{ alias }}
    {%- else -%}
        array_agg({{ column }}) filter (where {{ column }} is not null) as {{ alias }}
    {%- endif -%}

{% endmacro %}
