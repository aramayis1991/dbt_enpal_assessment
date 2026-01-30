with source as (
    select * from {{ source('pipedrive', 'activity_types') }}
),

renamed as (
    select
        id as activity_type_id,
        name as activity_name,
        type as activity_key -- This matches the 'type' column in the activity table
    from source
)

select * from renamed