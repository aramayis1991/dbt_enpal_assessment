{{
    config(
        materialized='view',
        tags=['staging', 'pipedrive', 'dimension']
    )
}}

/*
Staging model for activity types
*/

with source as (
    select * from {{ source('pipedrive_raw', 'activity_types') }}
),

cleaned as (
    select
        id as activity_type_id,
        type as activity_code,
        name as activity_name,
        case 
            when active = 'Yes' then true
            when active = 'No' then false
            else false
        end as is_active
        
    from source
)

select * from cleaned