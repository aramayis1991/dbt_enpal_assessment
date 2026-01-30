with source as (
    select * from {{ source('pipedrive', 'activity') }}
),

renamed as (
    select
        activity_id,
        deal_id,
        assigned_to_user as user_id,
        type as activity_type,
        done as is_done,
        -- We use 'due_to' as the timestamp for when the activity happened
        due_to as activity_occurred_at
    from source
)

select * from renamed