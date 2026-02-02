
  
    

  create  table "postgres"."public_pipedrive_analytics"."int_activity_by_deal__dbt_tmp"
  
  
    as
  
  (
    

/*
Intermediate model: Activity Aggregations by Deal
Aggregates completed activities for each deal to identify sub-funnel steps
*/

with activities as (
    select * from "postgres"."public_pipedrive_analytics"."stg_pipedrive__activity"
),

activity_types as (
    select * from "postgres"."public_pipedrive_analytics"."stg_pipedrive__activty_types"
),

-- Only completed activities
completed_activities as (
    select
        a.deal_id,
        a.activity_type,
        at.activity_name,
        a.activity_timestamp,
        a.activity_date,
        a.activity_month,
        a.activity_quarter,
        a.activity_year,
        a.assigned_user_id
    from activities a
    left join activity_types at 
        on a.activity_type = at.activity_code
    where a.is_completed = true
),

-- Aggregate by deal and activity type
activity_summary as (
    select
        deal_id,
        activity_type,
        activity_name,
        
        -- First occurrence
        min(activity_timestamp) as first_activity_timestamp,
        min(activity_date) as first_activity_date,
        min(activity_month) as first_activity_month,
        min(activity_quarter) as first_activity_quarter,
        min(activity_year) as first_activity_year,
        
        -- Last occurrence
        max(activity_timestamp) as last_activity_timestamp,
        max(activity_date) as last_activity_date,
        
        -- Count
        count(*) as activity_count,
        
        -- User assignments
        count(distinct assigned_user_id) as unique_users_assigned
        
    from completed_activities
    group by 
        deal_id,
        activity_type,
        activity_name
),

-- Pivot to get specific activity types as columns
deal_activity_metrics as (
    select
        deal_id,
        
        -- Sales Call 1 (meeting type)
        max(case when activity_type = 'meeting' then first_activity_timestamp end) as sales_call_1_first_timestamp,
        max(case when activity_type = 'meeting' then first_activity_month end) as sales_call_1_first_month,
        max(case when activity_type = 'meeting' then activity_count end) as sales_call_1_count,
        
        -- Sales Call 2 (sc_2 type)
        max(case when activity_type = 'sc_2' then first_activity_timestamp end) as sales_call_2_first_timestamp,
        max(case when activity_type = 'sc_2' then first_activity_month end) as sales_call_2_first_month,
        max(case when activity_type = 'sc_2' then activity_count end) as sales_call_2_count,
        
        -- Follow-up calls
        max(case when activity_type = 'follow_up' then first_activity_timestamp end) as follow_up_first_timestamp,
        max(case when activity_type = 'follow_up' then first_activity_month end) as follow_up_first_month,
        max(case when activity_type = 'follow_up' then activity_count end) as follow_up_count,
        
        -- After close calls
        max(case when activity_type = 'after_close_call' then first_activity_timestamp end) as after_close_first_timestamp,
        max(case when activity_type = 'after_close_call' then first_activity_month end) as after_close_first_month,
        max(case when activity_type = 'after_close_call' then activity_count end) as after_close_count,
        
        -- Overall activity metrics
        count(distinct activity_type) as unique_activity_types,
        sum(activity_count) as total_activities
        
    from activity_summary
    group by deal_id
),

-- Add flags for funnel sub-steps
deal_funnel_activities as (
    select
        *,
        
        -- Flags for inclusion in funnel sub-steps
        case when sales_call_1_first_timestamp is not null then true else false end as has_sales_call_1,
        case when sales_call_2_first_timestamp is not null then true else false end as has_sales_call_2,
        
        -- Activity coverage score (0-100)
        case 
            when total_activities >= 10 then 100
            when total_activities >= 5 then 75
            when total_activities >= 3 then 50
            when total_activities >= 1 then 25
            else 0
        end as activity_engagement_score
        
    from deal_activity_metrics
)

select * from deal_funnel_activities+
  );
  