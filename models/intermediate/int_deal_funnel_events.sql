-- Combine stage transitions and sales call events
-- into a unified funnel event stream
with stage_funnel_events as (
  select
    e.deal_id,
    m.funnel_step,
    m.kpi_name,
    e.entered_at as event_at,
    m.step_order
  from {{ ref('int_deal_stage_events') }} e
  join {{ ref('stage_funnel_mapping') }} m
    on e.stage_id = m.stage_id
),
sales_call_funnel_events as (
  select
    c.deal_id,
    m.funnel_step,
    m.kpi_name,
    c.activity_time as event_at,
    m.step_order
  from {{ ref('int_sales_calls') }} c
  join {{ ref('stage_funnel_mapping') }} m
    on m.funnel_step_num = case
                when c.call_number = 1 then 2.1
                when c.call_number = 2 then 3.1
            end
  where c.activity_time is not null
),
funnel_events as (
  select * from stage_funnel_events
  union all
  select * from sales_call_funnel_events
)
select
  deal_id,
  funnel_step,
  kpi_name,
  event_at,
  step_order
from funnel_events
