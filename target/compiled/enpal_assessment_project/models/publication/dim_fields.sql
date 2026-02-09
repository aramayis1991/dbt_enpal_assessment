WITH S AS (SELECT * FROM "postgres"."public_base"."base_fields")

SELECT
    field_id,
    field_key,
    field_name,
    field_value_options,
    uid,
    now() AS updated_at
FROM S