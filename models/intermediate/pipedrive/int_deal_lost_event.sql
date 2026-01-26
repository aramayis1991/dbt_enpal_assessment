select
  event_id,
  deal_id,
  event_at,
  lost_reason_id
from (
  select
    event_id,
    deal_id,
    event_at,
    new_value::int as lost_reason_id
  from {{ ref('int_deal_all_events') }}
  where event_type = 'lost'
) x