
  create view "postgres"."public_presentation_analytics"."rep_sales_funnel_monthly__dbt_tmp"
    
    
  as (
    with monthly_stage_changes as (
    select
        date_trunc('month', f.change_time) as month,
        st.stage_name as funnel_step,
        f.deal_id
    from "postgres"."public_analytics"."fact_deals" f
    left join "postgres"."public_analytics"."dim_stages" st
        on f.stage_id = st.stage_id
    where f.changed_field_key = 'stage_id'
)

select
    month,
    'Sales Funnel' as kpi_name,
    funnel_step,
    count(distinct deal_id) as deals_count
from monthly_stage_changes
group by month, funnel_step
order by month, funnel_step
  );