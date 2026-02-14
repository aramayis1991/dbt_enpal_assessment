
  
    

  create  table "postgres"."public_pipedrive_analytics"."rep_sales_funnel_daily_detail__dbt_tmp"
  
  
    as
  
  (
    

with funnel as (
    select
        'stage' as event_source,
        deal_id,
        change_time as event_at,
        stage_id as event_id,
        stage_name as event_name
    from "postgres"."public_pipedrive_mart"."fact_deal_stage"

    union all

    select
        'activity',
        deal_id,
        due_to,
        activity_type_id,
        case
            when is_done
                then activity_name
            else concat(activity_name, ' (Not Done)')
        end
    from "postgres"."public_pipedrive_mart"."fact_activity"
    where activity_type_id in (1, 2)
)

select
    md5(deal_id::text || '_' || funnel_step::text || '_' || event_at::date)
        as deal_funnel_daily_id,
    f.deal_id,
    f.event_source,
    date_trunc('day', f.event_at)::date as report_date,
    f.event_name,
    lf.funnel_step,
    row_number()
        over (partition by f.deal_id order by f.event_at asc)
        as event_order
from funnel as f
left outer join "postgres"."public_pipedrive_mart"."lookup_funnel" as lf
    on
        f.event_id
        = case
            when event_source = 'stage' then lf.stage_id when
                event_source = 'activity'
                then lf.activity_type_id
        end
  );
  