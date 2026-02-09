
  create view "postgres"."public_base"."base_fields__dbt_tmp"
    
    
  as (
    WITH S AS (SELECT * FROM "postgres"."public_raw"."raw_fields")

SELECT
    CAST(id AS bigint) AS field_id,
    CAST(field_key AS varchar) AS field_key,
    CAST(name AS varchar) AS field_name,
    -- keep options as JSON for downstream flexibility
    CAST(field_value_options AS json) AS field_value_options,
    uid,
    loaded_at,
    deleted_at
FROM S
WHERE deleted_at IS NULL
  );