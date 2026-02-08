with source as (
    select * from {{ ref('stg_activity_types') }}
)

select
    id as activity_type_id,          -- rename here
    activity_type as activity_type_name
from source
  
