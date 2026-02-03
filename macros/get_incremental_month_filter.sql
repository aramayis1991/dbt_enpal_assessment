{% macro get_incremental_month_filter(month_column, lookback_months) %}
{#
  Generates a WHERE clause for incremental models that aggregate by month.
  
  Parameters:
    month_column: name of the month column in the source table
    lookback_months: how many months back to reprocess
  
  Usage:
    {% if is_incremental() %}
    where {{ get_incremental_month_filter('event_month', 1) }}
    {% endif %}
  
  Returns just the condition (without WHERE keyword):
    event_month >= (subquery) - interval '1 month'
#}
{{ month_column }} >= (
    select coalesce(max(month), date_trunc('month', current_date))
    from {{ this }}
) - interval '{{ lookback_months }} month'
{%- endmacro %}