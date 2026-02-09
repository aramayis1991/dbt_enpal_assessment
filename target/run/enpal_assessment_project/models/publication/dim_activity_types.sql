
  
    

  create  table "postgres"."public_publication"."dim_activity_types__dbt_tmp"
  
  
    as
  
  (
    WITH S AS (SELECT * FROM "postgres"."public_base"."base_activity_types")

SELECT
    activity_type_id,
    activity_type_name,
    activity_category,
    is_active,
    CASE WHEN activity_type_id = 1 THEN 2.1   -- Sales Call 1 after Qualified Lead
            WHEN activity_type_id = 2 THEN 3.1   -- Sales Call 2 after Needs Assessment
            ELSE NULL
    END AS funnel_step_order,
    uid,
    now() AS updated_at
FROM S
  );
  