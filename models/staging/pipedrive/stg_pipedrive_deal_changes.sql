with src as (
  select * from {{ source('postgres_public','deal_changes') }}
)
select
  deal_id::int                    as deal_id,
  change_time::timestamp          as change_at,
  changed_field_key::text         as changed_field_key,
  nullif(new_value::text,'')      as new_value
from src
