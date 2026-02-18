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

stage_counts as (
    select
        sfe.month,
        cast(s.funnel_step as numeric(3,1)) as funnel_step,
        s.kpi_name,
        count(distinct sfe.deal_id) as deals_count
    from {{ ref('int_deal_stage_first_entry') }} sfe
    left join steps s
      on s.source_type = 'stage'
     and sfe.stage_id = s.funnel_step
    group by 1,2,3
),

substep_counts as (
    select
        month,
        funnel_step,
        kpi_name,
        count(distinct deal_id) as deals_count
    from {{ ref('int_deal_first_activity_after_stage') }}
    group by 1,2,3
),

counts as (
    select * from stage_counts
    union all
    select * from substep_counts
)
select
    m.month,
    s.kpi_name,
    s.funnel_step,
    coalesce(c.deals_count, 0) as deals_count
from months m
cross join steps s
left join counts c
  on m.month = c.month
 and s.funnel_step = c.funnel_step