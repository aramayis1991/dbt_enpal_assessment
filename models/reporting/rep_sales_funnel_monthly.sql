-- ==========================================================================
-- rep_sales_funnel_monthly
--
-- Sales funnel metrics aggregated by month and funnel step.
-- One row per (month, funnel_step) showing how many distinct deals
-- reached that step in that month.
--
-- Power BI reads this table directly to render:
--   - Funnel visualization (deal counts at each step)
--   - Month-over-month trends
--
-- INCREMENTAL STRATEGY:
--   Aggregate each source to monthly grain, then UNION.
--   This pushes the reduction earlier — aggregates 8.9k + 2.3k rows
--   separately, then UNIONs ~128 aggregated rows, instead of UNIONing
--   11k raw events then aggregating.
--
--   Uses get_incremental_month_filter macro for 1-month lookback.
--
-- GRAIN:
--   One row per (month, funnel_step).
--   unique_key = [month, funnel_step]
--
-- OUTPUT CONTRACT (assessment requirement):
--   month, kpi_name, funnel_step, deals_count
-- ==========================================================================

with stage_monthly as (
    select
        event_month as month,
        funnel_step,
        kpi_name,
        count(distinct deal_id) as deals_count
    from {{ ref('int_deal_stage_events') }}
    {% if is_incremental() %}
    where {{ get_incremental_month_filter('event_month', 1) }}
    {% endif %}
    group by 1, 2, 3
),

call_monthly as (
    select
        event_month as month,
        funnel_step,
        kpi_name,
        count(distinct deal_id) as deals_count
    from {{ ref('int_sales_call_events') }}
    {% if is_incremental() %}
    where {{ get_incremental_month_filter('event_month', 1) }}
    {% endif %}
    group by 1, 2, 3
)

select * from stage_monthly
union all
select * from call_monthly