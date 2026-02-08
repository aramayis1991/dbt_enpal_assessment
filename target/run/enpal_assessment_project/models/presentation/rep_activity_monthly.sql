
  create view "postgres"."public_presentation_analytics"."rep_activity_monthly__dbt_tmp"
    
    
  as (
    with monthly_activities as (
    select
        date_trunc('month', a.due_date) as month,
        a.activity_type as funnel_step,   -- use activity_type directly
        a.deal_id
    from "postgres"."public_analytics"."fact_activities" a
)

select
    month,
    'Activity' as kpi_name,
    funnel_step,
    count(distinct deal_id) as deals_count
from monthly_activities
group by month, funnel_step
order by month, funnel_step
  );