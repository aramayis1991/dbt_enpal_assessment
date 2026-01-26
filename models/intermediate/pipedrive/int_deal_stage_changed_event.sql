select
  event_id,
  deal_id,
  event_at,
  stage_id
from (
  select
    event_id,
    deal_id,
    event_at,
    new_value::int as stage_id
  from {{ ref('int_deal_all_events') }}
  where event_type = 'stage_changed'
) x