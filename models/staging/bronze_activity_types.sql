-- Staging model for activity type reference data.
with source as (

    select * from {{ source('pipedrive', 'activity_types') }}

),

activity_type_lookup as (

    -- Normalize type keys and cast active flags to boolean.
    select
        id::int                    as activity_type_id,
        trim(name)                 as activity_type_name,
        case when active = 'Yes' then true else false end as is_active,
        lower(trim(type))          as type_key
    from source

)

select * from activity_type_lookup
