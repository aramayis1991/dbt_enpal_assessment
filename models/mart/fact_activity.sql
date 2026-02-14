{{ config(
    materialized='table',
    unique_key='activity_id',
    schema='pipedrive_mart',
    alias='fact_activity'
) }}

select
    a.deal_id,
    a.activity_id,
    aty.activity_type_id,
    a.activity_type,
    aty.activity_name,
    a.assigned_to_user,
    a.due_to::timestamp as due_to,
    MAX(a.is_done::int)::boolean as is_done,
    CURRENT_TIMESTAMP::timestamp as loaded_at
from {{ ref('stg_activity') }} as a
left join {{ ref('stg_activity_type') }} as aty
    on a.activity_type = aty.activity_type
group by
    a.deal_id,
    a.activity_id,
    aty.activity_type_id,
    a.activity_type,
    aty.activity_name,
    a.assigned_to_user,
    a.due_to
