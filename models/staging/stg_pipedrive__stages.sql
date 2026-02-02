{{
    config(
        materialized='view',
        tags=['staging', 'pipedrive', 'dimension']
    )
}}

/*
Staging model for pipeline stages
*/

with source as (
    select * from {{ source('pipedrive_raw', 'stages') }}
),

cleaned as (
    select
        stage_id,
        stage_name,
        stage_id::text as stage_id_text,
        case 
            when stage_id in (1, 2, 3) then 'Early Stage'
            when stage_id in (4, 5, 6) then 'Mid Stage'
            when stage_id in (7, 8, 9) then 'Late Stage'
        end as stage_category,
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