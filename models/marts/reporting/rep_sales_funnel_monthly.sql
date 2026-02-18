select
  date_trunc('month', event_at)::date as month,
  kpi_name,
  funnel_step,
  count(distinct deal_id) as deals_count
from {{ ref('int_deal_funnel_events') }}
group by month,kpi_name,funnel_step
order by month, min(step_order)