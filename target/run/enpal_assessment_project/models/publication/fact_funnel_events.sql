
  
    

  create  table "postgres"."public_publication"."fact_funnel_events__dbt_tmp"
  
  
    as
  
  (
    

-- 1. Stage-based funnel events
with stage_events as (
    select
        deal_id,
        stage_id,
        stage_name,
        first_entered_ts as event_ts
    from "postgres"."public_base"."base_deal_stage_first_entry"
),

-- 2. Sales call funnel events
sales_call_events as (
    select distinct
        deal_id,
        case
            when sales_call_type = 'Sales Call 1' then 2
            when sales_call_type = 'Sales Call 2' then 3
        end as stage_id,
        sales_call_type as stage_name,
        due_to_ts as event_ts
    from "postgres"."public_base"."base_activity"
    where sales_call_type is not null
),

-- 3. Union all funnel events
unioned as (
    select * from stage_events
    union all
    select * from sales_call_events
)

select
    deal_id,
    stage_id,
    stage_name,
    event_ts,
    date_trunc('month', event_ts)::date as month
from unioned
  );
  