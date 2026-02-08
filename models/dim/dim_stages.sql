with source as (
    select * from {{ ref('stg_stages') }}
)

select
    stage_id,
    stage_name
from source
  
