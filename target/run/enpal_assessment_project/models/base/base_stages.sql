
  create view "postgres"."public_base"."base_stages__dbt_tmp"
    
    
  as (
    WITH S AS (SELECT * FROM "postgres"."public_raw"."raw_stages")

SELECT
    CAST(stage_id AS bigint) AS stage_id,
    CAST(stage_name AS varchar) AS stage_name,
    uid,
    loaded_at,
    deleted_at
FROM S
WHERE deleted_at IS NULL
  );