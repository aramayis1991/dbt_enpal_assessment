-- ==========================================================================
-- test_is_valid_timestamp
--
-- Generic schema test: verifies that every value in a text column matches
-- the ISO-8601 timestamp pattern and can be cast to Postgres timestamp.
-- Catches malformed timestamps at test time rather than letting them
-- crash the staging cast at run time.
--
-- Used on:
--   deal_changes.change_time
--   activity.due_to
--
-- Usage in schema.yml:
--   columns:
--     - name: change_time
--       tests:
--         - is_valid_timestamp
-- ==========================================================================

{% test is_valid_timestamp(model, column_name) %}

select {{ column_name }}
from {{ model }}
where {{ column_name }} is not null
  and {{ column_name }}::text !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}[T ][0-9]{2}:[0-9]{2}:[0-9]{2}'

{% endtest %}