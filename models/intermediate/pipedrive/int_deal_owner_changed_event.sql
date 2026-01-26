select
  event_id,
  deal_id,
  event_at,
  owner_user_id
from (
  select
    event_id,
    deal_id,
    event_at,
    new_value::int as owner_user_id
  from {{ ref('int_deal_all_events') }}
  where event_type = 'owner_changed'
) x