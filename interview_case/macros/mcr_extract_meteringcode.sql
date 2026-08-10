{#
    Metering codes of every kind share one column in the source system. They are
    told apart by their shape, because the type column is not reliable:
      - melo (Messlokation)  : 33 characters, starts with 'DE'
      - malo (Marktlokation) : exactly 11 digits

    Usage:
        {{ mcr_extract_meteringcode('utzp_meteringcode', 'melo') }} as utzp_melo
#}

{% macro mcr_extract_meteringcode(column, kind) %}

    {%- if kind == 'melo' -%}
        case
            when len({{ column }}) = 33 and starts_with({{ column }}, 'DE') then {{ column }}
        end
    {%- elif kind == 'malo' -%}
        case
            when len({{ column }}) = 11 and try_cast({{ column }} as bigint) is not null then {{ column }}
        end
    {%- else -%}
        {{ exceptions.raise_compiler_error("kind must be 'melo' or 'malo', got: " ~ kind) }}
    {%- endif -%}

{% endmacro %}
