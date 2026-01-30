
  
    

  create  table "postgres"."public_pipedrive_analytics"."int_sales_funnel_tracker__dbt_tmp"
  
  
    as
  
  (
    with deal_changes as (
    select * from "postgres"."public_pipedrive_analytics"."stg_pipedrive__deal_changes"
),

stages as (
    select * from "postgres"."public_pipedrive_analytics"."stg_pipedrive__stages"
),

activities as (
    select * from "postgres"."public_pipedrive_analytics"."stg_pipedrive__activities"
),

activity_types as (
    select * from "postgres"."public_pipedrive_analytics"."stg_pipedrive__activity_types"
),

loss_reasons as (
    select * from "postgres"."public_pipedrive_analytics"."stg_pipedrive__loss_reasons"
),

-- 1. Deal Creation, this will be the first entry to the Funnel
-- We map the creation event ('add_time') to the first stage in the pipeline.
creation_events as (
    select
        dc.deal_id,
        dc.changed_date as event_date,
        s.stage_name as funnel_step,
        cast(null as integer) as user_id
    from deal_changes dc
    join stages s on s.stage_id = 1
    where dc.field_key = 'add_time'
),

-- 2. Stage Movements let us capture as the deal progresses through the different stages of the Pipeline
-- We dynamically map the 'new_value' stage_id to its stage_name.
stage_events as (
    select
        dc.deal_id,
        dc.changed_date as event_date,
        s.stage_name as funnel_step,
        cast(null as integer) as user_id -- The deal_changes staging table doesn't capture who moved it
    from deal_changes dc
    join stages s on cast(dc.new_value as integer) = s.stage_id
    where dc.field_key = 'stage_id'
),

-- 3. Sales Call Activities 
-- We capture the specific Sales Calls (1 & 2) and attributing them to the deal_id & user who performed them.
call_events as (
    select
        a.deal_id,
        cast(a.activity_occurred_at as date) as event_date,
        at.activity_name as funnel_step,
        a.user_id -- The specific rep who made the call
    from activities a
    join activity_types at on a.activity_type = at.activity_key
    where a.is_done = true
      and at.activity_name in ('Sales Call 1', 'Sales Call 2')
),

-- 4. Loss Events, let us enrich the data with the right loss reason name
-- with this we can capture when a deal is marked as lost and WHY.
loss_events as (
    select
        dc.deal_id,
        dc.changed_date as event_date,
        -- Create a descriptive step name: "Lost: Product Mismatch"
        'Lost: ' || lr.lost_reason_label as funnel_step,
        cast(null as integer) as user_id
    from deal_changes dc
    join loss_reasons lr on dc.new_value = lr.lost_reason_id
    where dc.field_key = 'lost_reason'
),

-- 5. Combine all events into a single Funnel
unioned_events as (
    select * from creation_events
    union all
    select * from stage_events
    union all
    select * from call_events
    union all
    select * from loss_events
)

select 
    deal_id,
    event_date,
    funnel_step,
    user_id,
    1 as event_count
from unioned_events
where funnel_step is not null
  );
  