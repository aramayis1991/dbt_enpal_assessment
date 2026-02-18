with months as (
    select month from {{ ref('int_month_spine') }}
),

steps as (
    select
      funnel_step,
      kpi_name,
      source_type
    from {{ ref('dim_funnel_steps') }}
),

stage_entries as (
    select
        month,
        cast(stage_id as numeric(3,1)) as funnel_step,
        count(distinct deal_id) as deals_count
    from {{ ref('int_deal_stage_first_entry') }}
    group by 1,2
),

activity_entries as (
    select
        month,
        2.1::numeric(3,1) as funnel_step,
        count(distinct deal_id) as deals_count
    from {{ ref('int_deal_activity_month') }}
    where has_meeting = True
    group by 1,2

    union all

    select
        month,
        3.1::numeric(3,1) as funnel_step,
        count(distinct deal_id) as deals_count
    from {{ ref('int_deal_activity_month') }}
    where has_sc_2 = True
    group by 1,2
),

stages_and_activities as (
    select *
    from stage_entries

    union all

    select *
    from activity_entries
)

select
    m.month,
    s.kpi_name,
    s.funnel_step,
    coalesce(sa.deals_count, 0) as deals_count
from months m
cross join steps s
left join stages_and_activities sa
    on m.month = sa.month
   and s.funnel_step = sa.funnel_step