
  create view "postgres"."public_base"."base_activity_types__dbt_tmp"
    
    
  as (
    WITH S AS (SELECT * FROM "postgres"."public_raw"."raw_activity_types")

SELECT
    CAST(id AS bigint) AS activity_type_id,
    CAST(name AS varchar) AS activity_type_name,
    CASE WHEN lower(active) = 'yes' THEN true
         ELSE false
    END AS is_active,
    CAST(type AS varchar)       AS activity_category,
    uid,
    loaded_at,
    deleted_at
FROM S
WHERE deleted_at IS NULL
  );