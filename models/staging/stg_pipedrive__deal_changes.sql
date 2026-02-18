with src as (
    select
        deal_id,
        change_time,
        changed_field_key,
        new_value
    from {{ source('postgres_public', 'deal_changes') }}
),
typed as (
    select
        deal_id,
        change_time,
        changed_field_key,
        nullif(new_value, '') as new_value,
        case
            when changed_field_key in ('stage_id', 'user_id', 'lost_reason') then nullif(new_value, '')::int
            else null
        end as new_value_num
    from src
)
select * from typed
