with source as (
    select * 
    from {{ source('pipedrive', 'activity') }}
)

select
    activity_id,
    type,
    assigned_to_user,
    deal_id,
    done,
    due_to::timestamp as due_to
from source
  
