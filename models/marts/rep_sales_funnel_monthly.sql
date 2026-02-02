{{
    config(
        materialized='table',
        tags=['reporting', 'funnel', 'monthly']
    )
}}

/*
rep_sales_funnel_monthly
*/

with 
lead_generation_agg as (
    select
        change_month as month,
        count(distinct deal_id) as deals_count
    from {{ ref('stg_pipedrive__deal_changes') }}
    where changed_field_key = 'add_time'
        and change_month is not null
    group by change_month
),
stage_based_agg as (
    select
        first_entry_month as month,
        stage_id,
        count(distinct deal_id) as deals_count
    from {{ ref('int_deal_stage_history') }}
    where first_entry_month is not null
        and stage_id between 2 and 9 
    group by 
        first_entry_month,
        stage_id
),
activity_based_agg as (
    select
        sales_call_1_first_month as month,
        'sc_1' as activity_type,
        count(distinct deal_id) as deals_count
    from {{ ref('int_activity_by_deal') }}
    where has_sales_call_1 = true
        and sales_call_1_first_month is not null
    group by sales_call_1_first_month
    
    union all
    
    select
        sales_call_2_first_month as month,
        'sc_2' as activity_type,
        count(distinct deal_id) as deals_count
    from {{ ref('int_activity_by_deal') }}
    where has_sales_call_2 = true
        and sales_call_2_first_month is not null
    group by sales_call_2_first_month
),
combined_metrics as (
    select
        month,
        'Lead Generation' as kpi_name,
        1.0 as funnel_step,
        deals_count
    from lead_generation_agg
    
    union all
    
    select
        month,
        case stage_id
            when 2 then 'Qualified Lead'
            when 3 then 'Needs Assessment'
            when 4 then 'Proposal/Quote Preparation'
            when 5 then 'Negotiation'
            when 6 then 'Closing'
            when 7 then 'Implementation/Onboarding'
            when 8 then 'Follow-up/Customer Success'
            when 9 then 'Renewal/Expansion'
        end as kpi_name,
        stage_id::numeric as funnel_step,
        deals_count
    from stage_based_agg
    
    union all
    
    select
        month,
        case activity_type
            when 'sc_1' then 'Sales Call 1'
            when 'sc_2' then 'Sales Call 2'
        end as kpi_name,
        case activity_type
            when 'sc_1' then 2.1
            when 'sc_2' then 3.1
        end as funnel_step,
        deals_count
    from activity_based_agg
)

select 
    month,
    kpi_name,
    funnel_step,
    deals_count
from combined_metrics
order by
    month,
    funnel_step

