with stage_events as (
  select
    event_id,
    deal_id,
    event_at,
    event_rank_in_ts,
    new_value::int as stage_id
  from {{ ref('int_deal_all_events') }}
  where event_type = 'stage_changed'
),

ordered as (
  select
    deal_id,
    stage_id,
    event_at as valid_from,
    lead(event_at) over (
      partition by deal_id
      order by event_at, event_rank_in_ts
    ) as valid_to
  from stage_events
)

select
  deal_id,
  stage_id,
  valid_from,
  valid_to,
  (valid_to is null) as is_current
from ordered
