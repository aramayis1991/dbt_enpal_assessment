
  create view "postgres"."public_presentation_analytics"."rep_deal_activity_summary__dbt_tmp"
    
    
  as (
    with deal_stage as (
    select
        date_trunc('month', f.change_time) as month,
        st.stage_name as funnel_step,
        f.deal_id
    from "postgres"."public_analytics"."fact_deals" f
    left join "postgres"."public_analytics"."dim_stages" st
        on f.stage_id = st.stage_id
    where f.changed_field_key = 'stage_id'
),
deal_activity as (
    select
        date_trunc('month', a.due_date) as month,
        a.activity_type as funnel_step,   -- use activity_type directly
        a.deal_id
    from "postgres"."public_analytics"."fact_activities" a
)

select
    coalesce(ds.month, da.month) as month,
    'Deal + Activity Summary' as kpi_name,
    coalesce(ds.funnel_step, da.funnel_step) as funnel_step,
    count(distinct coalesce(ds.deal_id, da.deal_id)) as deals_count
from deal_stage ds
full outer join deal_activity da
    on ds.deal_id = da.deal_id
   and ds.month = da.month
group by coalesce(ds.month, da.month), coalesce(ds.funnel_step, da.funnel_step)
order by month, funnel_step
  );