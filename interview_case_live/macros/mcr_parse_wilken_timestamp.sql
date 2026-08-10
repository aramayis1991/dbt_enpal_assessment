{#
    The source system exports timestamps as text in German notation
    ('01.02.2024 00:00:00' or '01.02.2024'). Anything that does not match one of
    those formats becomes NULL instead of failing the run.
#}

{% macro mcr_parse_wilken_timestamp(column) %}

    coalesce(
        try_strptime({{ column }}, '%d.%m.%Y %H:%M:%S')
        , try_strptime({{ column }}, '%d.%m.%Y')
    )

{% endmacro %}
