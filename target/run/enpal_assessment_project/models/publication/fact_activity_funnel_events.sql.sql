
  
    

  create  table "postgres"."public_publication"."fact_activity_funnel_events.sql__dbt_tmp"
  
  
    as
  
  (
    WITH S AS (SELECT * FROM "postgres"."public_publication"."fact_activity"),
A AS (SELECT * FROM "postgres"."public_publication"."dim_activity_types")

SELECT
    S.activity_id,
    S.deal_id,
    S.activity_type_id,
    A.activity_type_name,
    S.due_date_key AS event_date,
    S.due_at AS event_at,
    MD5('activity_funnel' || S.activity_id || S.activity_type_id) AS activity_funnel_event_id,
    now() AS updated_at
FROM S
JOIN A ON S.activity_type_id = A.activity_type_id
WHERE A.activity_type_name IS NOT NULL
  );
  