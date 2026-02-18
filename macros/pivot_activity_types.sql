{# Pivoting activity table based on activity_type_code. It is needed in order to create a dynamic pivot table since Postgres misses the Pivot option  #}

{% macro activity_type_bool_pivot_cols(relation_name) %}

  {% if execute %}
    {% set sql %}
      select distinct activity_type_code
      from {{ relation_name }}
      where activity_type_code is not null
      order by 1
    {% endset %}

    {% set results = run_query(sql) %}
    {% set codes = results.columns[0].values() %}
  {% else %}
    {% set codes = [] %}
  {% endif %}

  {% for c in codes %}
    {% set col = 'has_' ~ (c | lower | replace('-', '_') | replace(' ', '_') | replace('/', '_')) %}
    bool_or(activity_type_code = '{{ c }}') as {{ col }}{% if not loop.last %},{% endif %}
  {% endfor %}
{% endmacro %}
