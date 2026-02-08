with source as (
    select * 
    from {{ source('pipedrive', 'activity_types') }}
)

select
    id,
    name as activity_type_name,
    active,
    type as activity_type
from source

