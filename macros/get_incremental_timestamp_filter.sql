{% macro get_incremental_timestamp_filter(timestamp_column, lookback_days=2) %}
{#
  Generates a WHERE clause for incremental models that filter by timestamp.
  Used in intermediate layer for event fact tables.
  
  Parameters:
    timestamp_column: name of the timestamp column in the source table
    lookback_days: how many days back to reprocess (default: 2)
  
  Usage:
    {% if is_incremental() %}
    where {{ get_incremental_timestamp_filter('due_to', 2) }}
    {% endif %}
  
  Returns just the condition (without WHERE keyword):
    due_to >= (subquery) - interval '2 days'
#}
{{ timestamp_column }} >= (
    select coalesce(max(event_ts), '1970-01-01'::timestamp)
    from {{ this }}
) - interval '{{ lookback_days }} day'
{%- endmacro %}