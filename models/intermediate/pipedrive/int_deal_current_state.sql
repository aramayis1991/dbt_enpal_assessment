with created as (
  select * from {{ ref('int_deal_created_event') }}
),

last_stage as (
  select distinct on (deal_id)
    deal_id,
    stage_id as current_stage_id,
    event_at  as stage_updated_at
  from {{ ref('int_deal_stage_changed_event') }}
  order by deal_id, event_at desc
),

last_owner as (
  select distinct on (deal_id)
    deal_id,
    owner_user_id as current_owner_user_id,
    event_at       as owner_updated_at
  from {{ ref('int_deal_owner_changed_event') }}
  order by deal_id, event_at desc
),

last_lost as (
  select distinct on (deal_id)
    deal_id,
    lost_reason_id,
    event_at as lost_at
  from {{ ref('int_deal_lost_event') }}
  order by deal_id, event_at desc
)

select
  c.deal_id,
  c.created_at,

  s.current_stage_id,
  s.stage_updated_at,

  o.current_owner_user_id,
  o.owner_updated_at,

  l.lost_reason_id,
  l.lost_at,

  case when l.lost_at is not null then true else false end as is_lost
from created c
left join last_stage s using (deal_id)
left join last_owner o using (deal_id)
left join last_lost  l using (deal_id)
