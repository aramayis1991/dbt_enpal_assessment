-- Staging model for activity events at activity_id grain.
with source as (

    select * from {{ source('pipedrive', 'activity') }}

),

activity_events as (

    -- Standardize data types used by downstream incremental models.
    select
        activity_id::int                               as activity_id,
        lower(trim(type))                              as activity_type_key,
        assigned_to_user::int                          as assigned_to_user_id,
        deal_id::int                                   as deal_id,
        done::boolean                                  as is_done,
        due_to::timestamp                              as due_at
    from source

)

select * from activity_events
