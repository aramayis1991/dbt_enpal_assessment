{{
    config(
        materialized='view'
    )
}}

select
    activity_id,
    trim(type)        as activity_type,
    assigned_to_user  as user_id,
    deal_id,
    done::boolean     as is_done,
    due_to::timestamp as due_at
from {{ source('pipedrive', 'activity') }}
where deal_id is not null
