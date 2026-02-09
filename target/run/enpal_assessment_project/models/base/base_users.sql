
  create view "postgres"."public_base"."base_users__dbt_tmp"
    
    
  as (
    WITH S AS (SELECT * FROM "postgres"."public_raw"."raw_users")

SELECT
    CAST(id AS bigint) AS user_id,
    CAST(name AS varchar) AS user_name,
    CAST(email AS varchar) AS user_email,
    CAST(modified AS timestamp) AS modified_at,
    uid,
    loaded_at,
    deleted_at
FROM S
WHERE deleted_at IS NULL
  );