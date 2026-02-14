{{ config(
    materialized='table',
    schema='pipedrive_analytics',
    alias='rep_sales_funnel_monthly_detail',
    unique_key=['deal_funnel_monthly_id']
) }}

with daily as (
    select
        *,
        date_trunc('month', report_date) as report_month_dt
    from {{ ref('rep_sales_funnel_daily_detail') }}
)

select
    md5(
        deal_id::text || '_' || funnel_step::text || '_' || report_month_dt
    )::text as deal_funnel_monthly_id,
    to_char(report_month_dt, 'YYYY-MM') as report_month,    
    deal_id,
    event_source,
    funnel_step,
    event_name,
    count(*) as event_count
from daily
group by deal_id, event_source, funnel_step, event_name, report_month_dt
