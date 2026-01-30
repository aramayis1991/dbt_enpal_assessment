
  
    

  create  table "postgres"."public_pipedrive_analytics"."rep_sales_funnel_monthly__dbt_tmp"
  
  
    as
  
  (
    with funnel_data as (
    select * from "postgres"."public_pipedrive_analytics"."int_sales_funnel_tracker"
),

-- 1. Deduplication (First Touch Attribution)
-- We find the EARLIEST date a deal entered each step.
-- This prevents double-counting if a deal moved in/out of a stage multiple times in one month.
deduped_steps as (
    select
        deal_id,
        funnel_step as raw_step_name,
        min(event_date) as first_event_date
    from funnel_data
    group by 1, 2
),

-- 2. Formatting & Ordering
-- We map the raw names to the specific strings requested in the requirements.
formatted_steps as (
    select
        deal_id,
        first_event_date,
        case
            -- Map Pipedrive Stage Names to Report Steps
	    --Adding Step 1,2,3 etc as per requirements since without the "Step 1...prefix, this will sort alphabetically by default.
            when raw_step_name = 'Lead Generation'              then 'Step 1: Lead Generation'
            when raw_step_name = 'Qualified lead'               then 'Step 2: Qualified Lead'
            when raw_step_name = 'Needs Assessment'             then 'Step 3: Needs Assessment'
            when raw_step_name = 'Proposal/Quote Preparation'   then 'Step 4: Proposal/Quote Preparation'
            when raw_step_name = 'Negotiation'                  then 'Step 5: Negotiation'
            when raw_step_name = 'Closing'                      then 'Step 6: Closing'
            when raw_step_name = 'Implementation/Onboarding'    then 'Step 7: Implementation/Onboarding'
            when raw_step_name = 'Follow-up/Customer Success'   then 'Step 8: Follow-up/Customer Success'
            when raw_step_name = 'Renewal/Expansion'            then 'Step 9: Renewal/Expansion'
            
            -- Map Activity Names to Report Sub-Steps
            when raw_step_name = 'Sales Call 1'                 then 'Step 2.1: Sales Call 1'
            when raw_step_name = 'Sales Call 2'                 then 'Step 3.1: Sales Call 2'
            
            -- Keep 'Lost' reasons as they are useful for extra context, even though they are not in 1-9 list
            else raw_step_name 
        end as funnel_step_ordered
    from deduped_steps
),

-- 3. Final Aggregation
monthly_summary as (
    select
        -- KPI: Month
        date_trunc('month', first_event_date)::date as month,
        
        -- KPI: Name
        'deals_count' as kpi_name,
        
        -- KPI: Funnel Step
        funnel_step_ordered as funnel_step,
        
        -- KPI: Value
        count(distinct deal_id) as deals_count
        
    from formatted_steps
    -- Filtering to ensure we only report on the steps that were properly mapped (plus Lost reasons)
    where funnel_step_ordered is not null
    group by 1, 2, 3
)

select * from monthly_summary
order by month desc, funnel_step
  );
  