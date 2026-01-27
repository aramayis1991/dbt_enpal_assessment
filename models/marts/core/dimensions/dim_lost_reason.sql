with f as (
  select *
  from {{ source('postgres_public', 'fields') }}
),

target as (
  select
    field_key,
    field_value_options::jsonb as options
  from f
  where field_key = 'lost_reason'
),

exploded as (
  select
    (jsonb_array_elements(options)->>'id')::int    as lost_reason_id,
    (jsonb_array_elements(options)->>'label')::text as lost_reason_label
  from target
)

select distinct
  lost_reason_id,
  lost_reason_label
from exploded
