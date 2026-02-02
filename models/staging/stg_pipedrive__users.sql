{{
    config(
        materialized='view',
        tags=['staging', 'pipedrive', 'dimension']
    )
}}

/*
Staging model for users
*/

with source as (
    select * from {{ source('pipedrive_raw', 'users') }}
),

cleaned as (
    select
        id as user_id,
        name as user_name,
        email as user_email,
        modified::timestamp as last_modified_at,
        date_trunc('day', modified::timestamp) as last_modified_date,
        split_part(name, ' ', 1) as first_name,
        split_part(name, ' ', 2) as last_name,
        lower(email) as email_normalized
        
    from source
)

select * from cleaned