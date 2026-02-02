
  
    

  create  table "postgres"."public_pipedrive_analytics"."int_deal_stage_history__dbt_tmp"
  
  
    as
  
  (
    

/*
Intermediate model: Deal Stage History
Tracks all stage transitions with first-entry logic to avoid double-counting
*/

with deal_changes as (
    select * from "postgres"."public_pipedrive_analytics"."stg_pipedrive__deal_changes"
),

stages as (
    select * from "postgres"."public_pipedrive_analytics"."stg_pipedrive__stages"
),

-- All stage transition events
stage_transitions as (
    select
        dc.deal_id,
        dc.change_time,
        dc.change_date,
        dc.change_month,
        dc.change_quarter,
        dc.change_year,
        dc.stage_id,
        s.stage_name,
        s.stage_category,
        s.funnel_step_number,
        
        -- Track entry sequence per deal per stage
        row_number() over (
            partition by dc.deal_id, dc.stage_id 
            order by dc.change_time
        ) as entry_sequence,
        
        -- Track overall progression
        row_number() over (
            partition by dc.deal_id 
            order by dc.change_time
        ) as overall_sequence,
        
        -- Previous and next stages
        lag(dc.stage_id) over (
            partition by dc.deal_id 
            order by dc.change_time
        ) as previous_stage_id,
        
        lag(s.stage_name) over (
            partition by dc.deal_id 
            order by dc.change_time
        ) as previous_stage_name,
        
        lead(dc.stage_id) over (
            partition by dc.deal_id 
            order by dc.change_time
        ) as next_stage_id,
        
        lead(s.stage_name) over (
            partition by dc.deal_id 
            order by dc.change_time
        ) as next_stage_name,
        
        -- Time in previous stage
        lag(dc.change_time) over (
            partition by dc.deal_id 
            order by dc.change_time
        ) as previous_stage_time
        
    from deal_changes dc
    inner join stages s on dc.stage_id = s.stage_id
    where dc.changed_field_key = 'stage_id'
        and dc.stage_id is not null
),

-- Calculate time spent in each stage
stage_duration as (
    select
        *,
        datediff('day', previous_stage_time, change_time) as days_in_previous_stage,
        
        -- Stage movement direction
        case 
            when previous_stage_id is null then 'First Entry'
            when stage_id > previous_stage_id then 'Forward'
            when stage_id < previous_stage_id then 'Backward'
            when stage_id = previous_stage_id then 'Re-entry'
        end as stage_movement_type
        
    from stage_transitions
),

-- First entry into each stage (for funnel counting)
first_stage_entry as (
    select
        deal_id,
        stage_id,
        stage_name,
        stage_category,
        funnel_step_number,
        change_time as first_entry_time,
        change_date as first_entry_date,
        change_month as first_entry_month,
        change_quarter as first_entry_quarter,
        change_year as first_entry_year,
        overall_sequence as first_entry_sequence,
        previous_stage_id as previous_stage_at_first_entry,
        previous_stage_name as previous_stage_name_at_first_entry
    from stage_duration
    where entry_sequence = 1  -- Only first time entering each stage
)

select * from first_stage_entry
  );
  