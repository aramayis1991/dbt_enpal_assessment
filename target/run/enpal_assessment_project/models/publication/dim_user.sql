
  
    

  create  table "postgres"."public_publication"."dim_user__dbt_tmp"
  
  
    as
  
  (
    WITH S AS (SELECT * FROM "postgres"."public_base"."base_users")

SELECT
    user_id,
    user_name,
    user_email,
    modified_at,
    uid,
    now() AS updated_at
FROM "postgres"."public_base"."base_users"
  );
  