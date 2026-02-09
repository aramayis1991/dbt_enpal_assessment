
  
    

  create  table "postgres"."public_publication"."fact_deal_stage_events__dbt_tmp"
  
  
    as
  
  (
    WITH S AS (SELECT * FROM "postgres"."public_base"."base_deal_changes"),
stage_changes AS (
    SELECT
        deal_id,
        changed_at,
        change_date_key,
        CAST(new_value AS bigint) AS stage_id,
        uid
    FROM S
    WHERE changed_field = 'stage_id'
)

SELECT
    deal_id,
    stage_id,
    changed_at AS stage_entered_at,
    change_date_key AS stage_entered_date,
    MD5('deal_stage' || deal_id || stage_id || changed_at) AS deal_stage_event_id,
    uid,
    now() AS updated_at
FROM stage_changes
  );
  