{{ config(
    materialized='table',
    schema='pipedrive_analytics',
    alias='rep_sales_funnel_monthly',
    unique_key = ['month', 'funnel_step']    
) }}

select
    report_month as month,
    event_name as kpi_name,
    funnel_step,
    count(distinct deal_id) as deals_count
from public_pipedrive_analytics.rep_sales_funnel_monthly_detail
group by month, event_name, funnel_step
order by month asc, funnel_step asc
