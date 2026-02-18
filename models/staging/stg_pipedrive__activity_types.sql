{{
    config(
        materialized='view'
    )
}}

select
    id           as activity_type_id,
    trim(name)   as activity_type_name,
    case when active = 'Yes' then true else false end as is_active,
    trim(type)   as type_key
from {{ source('pipedrive', 'activity_types') }}
