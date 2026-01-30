with source as (
    select * from {{ source('pipedrive', 'users') }}
),

renamed as (
    select
        id as user_id,
        name as user_name,
        email as user_email
    from source
)

select * from renamed