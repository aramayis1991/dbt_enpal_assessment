{{ config(materialized='table') }}

with created as (
  select
    date_trunc('month', created_at)::date as month,
    'created'::text as kpi_name,
    'Deal created'::text as funnel_step,
    count(distinct deal_id) as deals_count
  from {{ ref('int_deal_created_event') }}
  group by 1,2,3
),

entered_stage as (
  select
    date_trunc('month', event_at)::date as month,
    'entered_stage'::text as kpi_name,
    s.stage_name as funnel_step,
    count(distinct deal_id) as deals_count
  from {{ ref('int_deal_stage_changed_event') }} e
  join {{ ref('dim_stage') }} s
    on s.stage_id = e.stage_id
  group by 1,2,3
),

months as (
  select distinct month_start_date
  from {{ ref('dim_date') }}
),

in_stage_eom as (
  select
    m.month_start_date as month,
    'in_stage_eom'::text as kpi_name,
    s.stage_name as funnel_step,
    count(distinct ds.deal_id) as deals_count
  from months m
  join {{ ref('fct_deal_daily_snapshot') }} ds
    on ds.date_day = (m.month_start_date + interval '1 month - 1 day')::date
  join {{ ref('dim_stage') }} s
    on s.stage_id = ds.stage_id
  group by 1,2,3
)

select * from created
union all
select * from entered_stage
union all
select * from in_stage_eom