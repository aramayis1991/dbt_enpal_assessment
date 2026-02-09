WITH S AS (SELECT * FROM {{ ref('base_fields') }})

SELECT
    field_id,
    field_key,
    field_name,
    field_value_options,
    uid,
    now() AS updated_at
FROM S