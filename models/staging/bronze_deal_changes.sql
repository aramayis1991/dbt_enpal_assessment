-- Staging model for raw deal change events.
with source as (

    select * from {{ source('pipedrive', 'deal_changes') }}

),

deal_change_events as (

    -- Normalize field keys and blank values for deterministic parsing.
    select
        deal_id::int                       as deal_id,
        change_time::timestamp             as changed_at,
        lower(trim(changed_field_key))     as field_key,
        nullif(trim(new_value), '')        as new_value
    from source

)

select * from deal_change_events
