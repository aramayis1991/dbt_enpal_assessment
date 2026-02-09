
  create view "postgres"."public_base"."base_deal_stage_enriched__dbt_tmp"
    
    
  as (
    

select
    d.deal_id,
    d.stage_id,
    s.stage_name,
    d.change_ts
from "postgres"."public_base"."base_deal_changes" d
left join "postgres"."public_base"."base_stages" s
    on d.stage_id = s.stage_id
  );