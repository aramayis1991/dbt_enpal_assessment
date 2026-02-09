
  
    

  create  table "postgres"."public_publication"."dim_deals__dbt_tmp"
  
  
    as
  
  (
    WITH S AS (SELECT * FROM "postgres"."public_base"."base_deal_changes"),
ranked_changes AS (
    SELECT
        deal_id,
        changed_field,
        new_value,
        uid,
        ROW_NUMBER() OVER (PARTITION BY deal_id, changed_field ORDER BY changed_at DESC) AS rn
    FROM S
)

SELECT
    deal_id,
    CAST(MAX(CASE WHEN changed_field = 'stage_id' AND rn = 1
                    THEN new_value END) AS bigint) AS current_stage_id,
    CAST(MAX(CASE WHEN changed_field = 'user_id' AND rn = 1
                    THEN new_value END) AS bigint) AS owner_user_id,
    CAST(MAX(CASE WHEN changed_field = 'lost_reason' AND rn = 1
                    THEN new_value END) AS bigint) AS lost_reason_id,
    uid,
    now() AS updated_at
FROM ranked_changes
WHERE rn = 1
GROUP BY deal_id, uid
  );
  