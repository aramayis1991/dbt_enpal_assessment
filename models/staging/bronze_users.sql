-- Staging model for Pipedrive users with standardized column names.
with source as (

    select * from {{ source('pipedrive', 'users') }}

),

user_directory as (

    -- Keep raw identifiers and timestamps, rename.
    select
        id                         as user_id,
        name                       as user_name,
        email,
        modified                   as modified_at
    from source

)

select * from user_directory
