
  
    

  create  table "postgres"."public_publication"."fact_activities__dbt_tmp"
  
  
    as
  
  (
    WITH S AS (SELECT * FROM "postgres"."public_base"."base_activity"),
A AS (SELECT * FROM "postgres"."public_publication"."dim_activity_types")

SELECT
    S.activity_id AS activity_id,
    A.activity_type_id AS activity_type_id,
    S.assigned_user_id  AS assigned_user_id,
    S.deal_id AS deal_id,
    S.is_done AS is_done,
    S.due_at AS due_at,
    -- optional: date key for time-based analysis
    CAST(S.due_at AS date) AS due_date_key,
    S.uid,
    now() AS updated_at
FROM S
-- resolve activity type code → surrogate key
LEFT JOIN A ON S.activity_type = A.activity_category
  );
  