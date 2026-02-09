
  
    

  create  table "postgres"."public_publication"."fact_deal_change__dbt_tmp"
  
  
    as
  
  (
    WITH S AS (SELECT * FROM "postgres"."public_base"."base_deal_changes")

SELECT
    deal_id,
    changed_at,
    CAST(changed_at AS date) AS change_date_key,
    changed_field_key,
    new_value,
    uid,
    now() updated_at
FROM S
  );
  