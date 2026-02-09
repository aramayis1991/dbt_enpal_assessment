
  create view "postgres"."public_base"."base_activity__dbt_tmp"
    
    
  as (
    WITH S AS (SELECT * FROM "postgres"."public_raw"."raw_activity")

SELECT
    CAST(activity_id AS bigint) AS activity_id,
    CAST(type AS varchar) AS activity_type,
    CAST(assigned_to_user AS bigint) AS assigned_user_id,
    CAST(deal_id AS bigint) AS deal_id,
    CASE WHEN lower(done::text) = 'true' THEN true
         ELSE false
    END AS is_done,
    CAST(due_to AS timestamp) AS due_at,
    uid,
    loaded_at,
    deleted_at
FROM S
WHERE deleted_at IS NULL
  );