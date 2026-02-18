{{
    config(
        materialized='table'
    )
}}

with funnel_step_order as (
    -- Explicit ordering for all funnel steps including activity sub-steps.
    -- step_order is used for sorting only, not exposed in output.
    select *
    from (values
        ('1',    1),
        ('2',    2),
        ('2.1',  3),
        ('3',    4),
        ('3.1',  5),
        ('4',    6),
        ('5',    7),
        ('6',    8),
        ('7',    9),
        ('8',   10),
        ('9',   11)
    ) as t(funnel_step, step_order)
),

monthly_counts as (
    select
        entry_month          as month,
        funnel_step,
        step_label           as kpi_name,
        count(distinct deal_id) as deals_count
    from {{ ref('int_funnel_entries') }}
    group by entry_month, funnel_step, step_label
)

select
    mc.month,
    mc.kpi_name,
    mc.funnel_step,
    mc.deals_count
from monthly_counts mc
inner join funnel_step_order fso
    on mc.funnel_step = fso.funnel_step
order by
    mc.month,
    fso.step_order
