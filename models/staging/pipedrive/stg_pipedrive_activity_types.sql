with src as (
  select * from {{ source('postgres_public','activity_types') }}
)
select
  id::int        as activity_type_id,
  name::text     as activity_type_name,
  active::text   as is_active_raw,
  type::text     as activity_type_key,
  case
    when lower(active::text) in ('yes') then true
    else false
  end            as is_active
from src
