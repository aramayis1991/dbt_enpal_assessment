with stage_first as (
    select
        deal_id,
        stage_id,
        first_stage_time
    from {{ ref('int_deal_stage_first_entry') }}
    where stage_id in (2, 3) -- Qualified lead; Needs Assessment
),

activities as (
    select
        deal_id,
        activity_type_code,
        due_to as activity_time
    from {{ ref('stg_pipedrive__activity_dedup') }}
    where due_to is not null
),

sales_call_1_candidates as (
    select
        a.deal_id,
        2.1::numeric(3,1) as funnel_step,
        'Step 2.1: Sales Call 1' as kpi_name,
        a.activity_time
    from activities a
    join stage_first s
      on a.deal_id = s.deal_id
     and s.stage_id = 2
     and a.activity_time > s.first_stage_time
    where a.activity_type_code = 'meeting'
),

sales_call_1 as (
    select
        deal_id,
        funnel_step,
        kpi_name,
        min(activity_time) as first_activity_time
    from sales_call_1_candidates
    group by 1,2,3
),

sales_call_2_candidates as (
    select
        a.deal_id,
        3.1::numeric(3,1) as funnel_step,
        'Step 3.1: Sales Call 2' as kpi_name,
        a.activity_time
    from activities a
    join stage_first s
      on a.deal_id = s.deal_id
     and s.stage_id = 3
     and a.activity_time > s.first_stage_time
    where a.activity_type_code = 'sc_2'
),

sales_call_2 as (
    select
        deal_id,
        funnel_step,
        kpi_name,
        min(activity_time) as first_activity_time
    from sales_call_2_candidates
    group by 1,2,3
),

united as (
    select * from sales_call_1
    union all
    select * from sales_call_2
)

select
    deal_id,
    funnel_step,
    kpi_name,
    first_activity_time,
    date_trunc('month', first_activity_time)::date as month
from united