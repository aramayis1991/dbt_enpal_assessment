{{
    config(
        materialized='view',
        tags=['staging', 'pipedrive']
    )
}}

/*
Staging model for activity data from Pipedrive
*/

with source as (
    select * from {{ source('pipedrive_raw', 'activity') }}
),

cleaned as (
    select
        activity_id,
        deal_id,
        assigned_to_user as assigned_user_id,
        type as activity_type,
        done as is_completed,
        due_to::timestamp as activity_timestamp,
        date_trunc('day', due_to::timestamp) as activity_date,
        date_trunc('month', due_to::timestamp) as activity_month,
        date_trunc('quarter', due_to::timestamp) as activity_quarter,
        date_trunc('year', due_to::timestamp) as activity_year,
        case 
            when done = true then 'Completed'
            when done = false then 'Pending'
        end as activity_status
        
    from source
)

select * from cleaned