{# macros/aggregate_helpers.sql #}

{% macro mcr_agg_distinct_array_non_null(column_name, alias_name=None) -%}
  {{ return(adapter.dispatch('mcr_agg_distinct_array_non_null', 'dbt_utils')(column_name, alias_name)) }}
{%- endmacro %}

{% macro default__mcr_agg_distinct_array_non_null(column_name, alias_name=None) -%}
  {% set col_alias = alias_name if alias_name is not none else 'agg_' ~ column_name %}
  array_agg(distinct {{ column_name }}) filter (where {{ column_name }} is not null) as {{ col_alias }}
{%- endmacro %}

{% macro snowflake__mcr_agg_distinct_array_non_null(column_name, alias_name=None) -%}
  {% set col_alias = alias_name if alias_name is not none else 'agg_' ~ column_name %}
  {# Snowflake ARRAY_AGG ignores NULLs by default, so the FILTER clause is unnecessary #}
  array_agg(distinct {{ column_name }}) as {{ col_alias }}
{%- endmacro %}

{# Note: If you are not using dbt_utils or want to manage dispatch within your own project,
   you might call dispatch like this instead:
   {{ return(adapter.dispatch('mcr_agg_distinct_array_non_null')(column_name, alias_name)) }}
   Just ensure the macro naming convention (default__..., snowflake__...) is followed.
   The 'dbt_utils' in the dispatch call tells dbt to look for macros within that package if installed,
   which is a common pattern but not strictly necessary if the macros are in your local project.
#}
