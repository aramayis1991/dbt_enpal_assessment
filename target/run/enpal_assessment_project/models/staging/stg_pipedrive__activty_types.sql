
  create view "postgres"."public_pipedrive_analytics"."stg_pipedrive__activty_types__dbt_tmp"
    
    
  as (
    

/*
Staging model for activity types
Maps activity type codes to display names
*/

with source as (
    select * from "postgres"."public"."activity_types"
),

cleaned as (
    select
        -- Primary identifiers
        id as activity_type_id,
        type as activity_code,
        
        -- Descriptive fields
        name as activity_name,
        
        -- Status flag
        case 
            when active = 'Yes' then true
            when active = 'No' then false
            else false
        end as is_active
        
    from source
)

select * from cleaned
  );