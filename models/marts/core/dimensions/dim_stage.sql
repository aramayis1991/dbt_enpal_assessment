with s as (
  select *
  from {{ ref('stg_pipedrive_stages') }}
)

select
  stage_id,
  stage_name,
  stage_id as stage_order
from s