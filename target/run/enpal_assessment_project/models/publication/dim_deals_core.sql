
  
    

  create  table "postgres"."public_publication"."dim_deals_core__dbt_tmp"
  
  
    as
  
  (
    WITH S AS (
    SELECT
        deal_id,
        changed_field,
        new_value,
        ROW_NUMBER() OVER (
            PARTITION BY deal_id, changed_field
            ORDER BY changed_at DESC
        ) AS rn
    FROM "postgres"."public_base"."base_deal_changes"
)

SELECT
    deal_id,
    CAST(MAX(CASE WHEN changed_field = 'stage_id' AND rn = 1
        THEN new_value END) AS bigint)     AS stage_id,
    CAST(MAX(CASE WHEN changed_field = 'user_id' AND rn = 1
        THEN new_value END) AS bigint)     AS owner_user_id
FROM S
WHERE rn = 1
GROUP BY deal_id
  );
  