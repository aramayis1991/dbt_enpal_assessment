
  create view "postgres"."public_pipedrive_analytics"."stg_pipedrive__deal_changes__dbt_tmp"
    
    
  as (
    

/*
Staging model for deal_changes
Cleans and standardizes deal change events from source
*/

with source as (
    select * from "postgres"."public"."deal_changes"
),

cleaned as (
    select
        -- Primary identifiers
        deal_id,
        
        -- Temporal fields
        change_time::timestamp as change_time,
        date_trunc('day', change_time::timestamp) as change_date,
        date_trunc('month', change_time::timestamp) as change_month,
        date_trunc('quarter', change_time::timestamp) as change_quarter,
        date_trunc('year', change_time::timestamp) as change_year,
        
        -- Change metadata
        changed_field_key,
        new_value,
        
        -- Typed fields for specific changes
        case 
            when changed_field_key = 'stage_id' 
            then new_value::integer 
        end as stage_id,
        
        case 
            when changed_field_key = 'user_id' 
            then new_value::integer 
        end as user_id,
        
        case 
            when changed_field_key = 'lost_reason' 
            then new_value::integer 
        end as lost_reason_id,
        
        case 
            when changed_field_key = 'add_time' 
            then new_value::timestamp 
        end as deal_created_at
        
    from source
)

select * from cleaned
  );