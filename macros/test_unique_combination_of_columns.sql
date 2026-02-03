{% test unique_combination_of_columns(model, combination_of_columns) %}
-- ==========================================================================
-- unique_combination_of_columns
--
-- Generic schema test: verifies that a combination of columns is unique
-- across all rows in the model.
--
-- Returns rows where the combination appears more than once (duplicates).
-- If any rows are returned, the test fails.
--
-- Usage in schema.yml:
--   tests:
--     - unique_combination_of_columns:
--         combination_of_columns:
--           - column_a
--           - column_b
-- ==========================================================================

select
    {% for col in combination_of_columns %}
    {{ col }}{{ "," if not loop.last }}
    {% endfor %}
from {{ model }}
group by
    {% for col in combination_of_columns %}
    {{ col }}{{ "," if not loop.last }}
    {% endfor %}
having count(*) > 1

{% endtest %}