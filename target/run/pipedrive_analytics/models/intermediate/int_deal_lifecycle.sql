
  
    

  create  table "postgres"."public_intermediate"."int_deal_lifecycle__dbt_tmp"
  
  
    as
  
  (
    

/*
Intermediate model: Deal Lifecycle
Tracks the complete lifecycle of each deal including:
- Creation date
- Stage progression
- Current state
- Key milestones
*/

with deal_changes as (
    select * from "postgres"."public_staging"."stg_pipedrive__deal_changes"
),

-- Deal creation events
deal_creation as (
    select
        deal_id,
        deal_created_at as created_at,
        change_date as created_date,
        change_month as created_month,
        user_id as initial_owner_id
    from deal_changes
    where changed_field_key = 'add_time'
),

-- Stage transitions
stage_changes as (
    select
        deal_id,
        change_time,
        change_date,
        change_month,
        stage_id,
        row_number() over (
            partition by deal_id, stage_id 
            order by change_time
        ) as stage_entry_rank,
        row_number() over (
            partition by deal_id 
            order by change_time desc
        ) as reverse_rank,
        lag(stage_id) over (
            partition by deal_id 
            order by change_time
        ) as previous_stage_id,
        lead(stage_id) over (
            partition by deal_id 
            order by change_time
        ) as next_stage_id
    from deal_changes
    where changed_field_key = 'stage_id'
        and stage_id is not null
),

-- Current stage for each deal
current_stage as (
    select
        deal_id,
        stage_id as current_stage_id,
        change_time as current_stage_since
    from stage_changes
    where reverse_rank = 1
),

-- Lost deals
lost_deals as (
    select
        deal_id,
        lost_reason_id,
        change_time as lost_at,
        change_date as lost_date
    from deal_changes
    where changed_field_key = 'lost_reason'
        and lost_reason_id is not null
),

-- Deal owners
deal_owners as (
    select
        deal_id,
        user_id,
        change_time as owner_since,
        row_number() over (
            partition by deal_id 
            order by change_time desc
        ) as owner_rank
    from deal_changes
    where changed_field_key = 'user_id'
        and user_id is not null
),

current_owner as (
    select
        deal_id,
        user_id as current_owner_id
    from deal_owners
    where owner_rank = 1
)

-- Combine all lifecycle information
select
    dc.deal_id,
    
    -- Creation info
    dc.created_at,
    dc.created_date,
    dc.created_month,
    dc.initial_owner_id,
    
    -- Current state
    cs.current_stage_id,
    cs.current_stage_since,
    co.current_owner_id,
    
    -- Lost status
    ld.lost_reason_id,
    ld.lost_at,
    case when ld.deal_id is not null then true else false end as is_lost,
    
    -- Metrics
    extract(day from age(coalesce(ld.lost_at, current_timestamp), dc.created_at)) as days_in_pipeline,
    
    -- Stage progression count
    (select count(distinct stage_id) 
     from stage_changes sc 
     where sc.deal_id = dc.deal_id 
       and sc.stage_entry_rank = 1) as stages_reached

from deal_creation dc
left join current_stage cs on dc.deal_id = cs.deal_id
left join current_owner co on dc.deal_id = co.deal_id
left join lost_deals ld on dc.deal_id = ld.deal_id
  );
  