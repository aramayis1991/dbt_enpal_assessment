
  
    

  create  table "postgres"."public_publication"."dim_fields__dbt_tmp"
  
  
    as
  
  (
    WITH S AS (SELECT * FROM "postgres"."public_base"."base_fields")

SELECT
    field_id,
    field_key,
    field_name,
    field_value_options,
    uid,
    now() AS updated_at
FROM S
  );
  