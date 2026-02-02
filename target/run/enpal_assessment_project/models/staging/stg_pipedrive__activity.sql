
  create view "postgres"."public_pipedrive_analytics"."stg_pipedrive__activity__dbt_tmp"
    
    
  as (
    

/*
Staging model for activity data
Cleans and standardizes activity records from source
*/

with source as (
    select * from "postgres"."public"."activity"
),

cleaned as (
    select
        -- Primary identifiers
        activity_id,
        deal_id,
        assigned_to_user as assigned_user_id,
        
        -- Activity details
        type as activity_type,
        done as is_completed,
        
        -- Temporal fields
        due_to::timestamp as activity_timestamp,
        date_trunc('day', due_to::timestamp) as activity_date,
        date_trunc('month', due_to::timestamp) as activity_month,
        date_trunc('quarter', due_to::timestamp) as activity_quarter,
        date_trunc('year', due_to::timestamp) as activity_year,
        
        -- Derived flags
        case 
            when done = true then 'Completed'
            when done = false then 'Pending'
        end as activity_status
        
    from source
)

select * from cleaned
  );