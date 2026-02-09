
  create view "postgres"."public_base"."base_deal_changes__dbt_tmp"
    
    
  as (
    WITH S AS (SELECT * FROM "postgres"."public_raw"."raw_deal_changes")

SELECT
    CAST(deal_id AS bigint) AS deal_id,
    CAST(change_time AS timestamp) AS changed_at,
    CAST(change_time AS date) AS change_date_key,
    CAST(changed_field_key AS varchar) AS changed_field,
    CAST(new_value AS varchar) AS new_value,
    uid,
    loaded_at,
    deleted_at
FROM S
WHERE deleted_at IS NULL
  );