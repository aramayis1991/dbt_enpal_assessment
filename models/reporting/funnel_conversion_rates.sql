-- Funnel step-to-step conversion rates by month.

with step_order as (
    select *
    from (values
        ('1',   1),
        ('2',   2),
        ('2.1', 3),
        ('3',   4),
        ('3.1', 5),
        ('4',   6),
        ('5',   7),
        ('6',   8),
        ('7',   9),
        ('8',  10),
        ('9',  11)
    ) as t(funnel_step, step_order)
),

monthly_counts as (
    select
        fe.entry_month,
        fe.funnel_step,
        fe.step_label,
        so.step_order,
        count(distinct fe.deal_id) as deals_entered
    from {{ ref('int_funnel_entries') }} fe
    inner join step_order so on fe.funnel_step = so.funnel_step
    group by fe.entry_month, fe.funnel_step, fe.step_label, so.step_order
),

with_prev as (
    select
        entry_month,
        funnel_step,
        step_label,
        step_order,
        deals_entered,
        lag(deals_entered) over (
            partition by entry_month
            order by step_order
        ) as prev_step_deals
    from monthly_counts
)

select
    entry_month,
    funnel_step,
    step_label,
    deals_entered,
    prev_step_deals,
    round(
        100.0 * deals_entered / nullif(prev_step_deals, 0),
        1
    ) as conversion_pct
from with_prev
order by entry_month, step_order
