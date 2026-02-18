-- Identify the first two completed sales calls per deal
-- using activity history
with completed_activities as (
  select
    deal_id,
    due_to as activity_time,
    activity_type_key
  from {{ ref('stg_activity') }}
  where due_to is not null
    and is_done = true
),
sales_call_activities as (
  select
    a.deal_id,
    a.activity_time,
    t.activity_type_name
  from completed_activities a
  join {{ ref('stg_activity_types') }} t
    on a.activity_type_key = t.activity_type_key
  where t.is_active = true
    and t.activity_type_name in ('Sales Call 1', 'Sales Call 2')
),
deduplicated_calls as (
-- ensure one timestamp per deal + call type
  select
    deal_id,
    activity_type_name,
    min(activity_time) as activity_time
  from sales_call_activities
  group by deal_id,activity_type_name
),
ranked_calls  as (
-- order calls chronologically per deal
  select
    deal_id,
    activity_time,
    row_number() over (partition by deal_id order by activity_time) as call_number
  from deduplicated_calls
)
select
  deal_id,
  activity_time,
  call_number
from ranked_calls
where call_number in (1,2)
