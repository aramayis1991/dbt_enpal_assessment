-- Monthly funnel report with one row per month and configured funnel step.

with funnel_steps as (

    -- Static step map combining stage-based and activity-based funnel events.
    select 'Step 1'::text as funnel_step, 1 as step_order, 'Lead Generation'::text as kpi_name, 1::int as stage_id, null::text as activity_type_name
    union all select 'Step 2', 2, 'Qualified Lead', 2, null
    union all select 'Step 2.1', 3, 'Sales Call 1', null, 'Sales Call 1'
    union all select 'Step 3', 4, 'Needs Assessment', 3, null
    union all select 'Step 3.1', 5, 'Sales Call 2', null, 'Sales Call 2'
    union all select 'Step 4', 6, 'Proposal/Quote Preparation', 4, null
    union all select 'Step 5', 7, 'Negotiation', 5, null
    union all select 'Step 6', 8, 'Closing', 6, null
    union all select 'Step 7', 9, 'Implementation/Onboarding', 7, null
    union all select 'Step 8', 10, 'Follow-up/Customer Success', 8, null
    union all select 'Step 9', 11, 'Renewal/Expansion', 9, null

),

stage_events as (

    select
        date_trunc('month', st.transitioned_at)::date as month,
        fs.funnel_step,
        fs.kpi_name,
        st.deal_id
    from {{ ref('silver_deal_stage_transitions') }} st
    inner join funnel_steps fs
        on st.stage_id = fs.stage_id

),

activity_events as (

    select
        date_trunc('month', ia.due_at)::date as month,
        fs.funnel_step,
        fs.kpi_name,
        ia.deal_id
    from {{ ref('silver_deal_activities') }} ia
    inner join funnel_steps fs
        on ia.activity_type_name = fs.activity_type_name
    where ia.is_done = true

),

all_funnel_events as (

    -- Union stage transitions and qualifying completed activities.
    select month, funnel_step, kpi_name, deal_id
    from stage_events

    union all

    select month, funnel_step, kpi_name, deal_id
    from activity_events

),

event_counts as (

    select
        month,
        funnel_step,
        kpi_name,
        count(distinct deal_id) as deals_count
    from all_funnel_events
    group by month, funnel_step, kpi_name

),

month_bounds as (

    select
        min(month) as min_month,
        max(month) as max_month
    from all_funnel_events

),

months as (

    -- Build a continuous month series between observed min and max event months.
    select
        gs.month::date as month
    from month_bounds mb
    cross join lateral generate_series(
        mb.min_month,
        mb.max_month,
        interval '1 month'
    ) as gs(month)
    where mb.min_month is not null

),

scaffold as (

    -- Create full month-step scaffold to support zero-filled output rows.
    select
        m.month,
        fs.funnel_step,
        fs.kpi_name,
        fs.step_order
    from months m
    cross join funnel_steps fs

)

select
    s.month,
    s.kpi_name,
    s.funnel_step,
    coalesce(ec.deals_count, 0) as deals_count
from scaffold s
left join event_counts ec
    on s.month = ec.month
   and s.funnel_step = ec.funnel_step
order by s.month, s.step_order
