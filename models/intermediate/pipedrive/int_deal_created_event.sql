select
  deal_id,
  min(event_at) as created_at
from {{ ref('int_deal_all_events') }}
where event_type = 'created'
group by 1
