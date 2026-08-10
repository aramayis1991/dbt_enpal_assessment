{% macro mcr_load_columns(columns) %}
    {% for col in columns %}
        {{ col }} {% if not loop.last %}, {% endif %}
    {% endfor %}
{% endmacro %}
