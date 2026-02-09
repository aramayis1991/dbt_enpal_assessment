
  create view "postgres"."public_base"."base_deal_stage_first_entry__dbt_tmp"
    
    
  as (
    

select
    deal_id,
    stage_id,
    stage_name,
    min(change_ts) as first_entered_ts
from "postgres"."public_base"."base_deal_stage_enriched"
group by 1,2,3
  );