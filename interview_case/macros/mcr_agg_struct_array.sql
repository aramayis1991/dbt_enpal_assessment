{#
    Collapses a 1:N child relation into one array of structs, so several columns
    of every child row survive the aggregation. This is how we attach detail to a
    satellite without changing its grain.

    Usage:
        {{ mcr_agg_struct_array('malo_information', 'utmad_refmalo', 'utmad_utdeldir_edicode') }}

    Produces:
        array_agg(struct_pack(utmad_refmalo := utmad_refmalo, ...)) as malo_information
#}

{% macro mcr_agg_struct_array(alias) %}

    {%- set columns = varargs -%}

    {%- if columns | length == 0 -%}
        {{ exceptions.raise_compiler_error('mcr_agg_struct_array needs at least one column') }}
    {%- endif -%}

    array_agg(struct_pack(
        {%- for column in columns %}
        {{ column }} := {{ column }}{{ ',' if not loop.last }}
        {%- endfor %}
    )) as {{ alias }}

{% endmacro %}
