with crm_stages as (
    select 
        cast(stage_id as numeric) as funnel_step,
        stage_name as kpi_name
    from {{ ref('stg_pipedrive__stages') }}
),

custom_activity_steps as (
    -- Adding only the steps that don't exist in the 'stages' source
    select 2.1 as funnel_step, 'Step 2.1: Sales Call 1' as kpi_name
    union all
    select 3.1 as funnel_step, 'Step 3.1: Sales Call 2' as kpi_name
),

combined_steps as (
    select * from crm_stages
    union all
    select * from custom_activity_steps
)

select * from combined_steps
order by funnel_step