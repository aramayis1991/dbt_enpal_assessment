
  create view "postgres"."public_pipedrive_analytics"."stg_pipedrive__stages__dbt_tmp"
    
    
  as (
    

/*
Staging model for pipeline stages
Simple dimension table for stage definitions
*/

with source as (
    select * from "postgres"."public"."stages"
),

cleaned as (
    select
        -- Primary identifier
        stage_id,
        
        -- Descriptive fields
        stage_name,
        
        -- Derived fields
        stage_id::text as stage_id_text,
        
        -- Stage categorization
        case 
            when stage_id in (1, 2, 3) then 'Early Stage'
            when stage_id in (4, 5, 6) then 'Mid Stage'
            when stage_id in (7, 8, 9) then 'Late Stage'
        end as stage_category,
        
        -- Funnel step mapping
        case 
            when stage_id = 1 then 1
            when stage_id = 2 then 2
            when stage_id = 3 then 3
            when stage_id = 4 then 4
            when stage_id = 5 then 5
            when stage_id = 6 then 6
            when stage_id = 7 then 7
            when stage_id = 8 then 8
            when stage_id = 9 then 9
        end as funnel_step_number
        
    from source
)

select * from cleaned
  );