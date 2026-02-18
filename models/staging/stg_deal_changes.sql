select
  deal_id::bigint			 as deal_id,
  change_time::timestamp     as change_time,
  changed_field_key::text    as changed_field_key,
  new_value::text            as new_value
from {{ source('pipedrive', 'deal_changes') }}
where deal_id is not null