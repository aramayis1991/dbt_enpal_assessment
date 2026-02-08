
  create view "postgres"."public_presentation_analytics"."rep_deal_changes__dbt_tmp"
    
    
  as (
    select
    f.deal_id,
    f.change_time,
    f.changed_field_key,
    f.new_value,
    f.add_time,
    u.user_name,
    u.email as user_email,
    ds.stage_name,
    lr.lost_reason_name
from "postgres"."public_analytics"."fact_deals" f
left join "postgres"."public_analytics"."dim_users" u
    on f.user_id = u.user_id
left join "postgres"."public_analytics"."dim_stages" ds
    on f.stage_id = ds.stage_id
left join "postgres"."public_analytics"."dim_lost_reasons" lr
    on f.lost_reason_id = lr.lost_reason_id
  );