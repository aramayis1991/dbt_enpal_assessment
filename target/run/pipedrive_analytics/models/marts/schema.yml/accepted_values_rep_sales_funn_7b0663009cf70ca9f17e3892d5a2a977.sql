
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

with all_values as (

    select
        kpi_name as value_field,
        count(*) as n_records

    from "postgres"."public_marts"."rep_sales_funnel_monthly"
    group by kpi_name

)

select *
from all_values
where value_field not in (
    'Lead Generation','Qualified Lead','Sales Call 1','Needs Assessment','Sales Call 2','Proposal/Quote Preparation','Negotiation','Closing','Implementation/Onboarding','Follow-up/Customer Success','Renewal/Expansion'
)



  
  
      
    ) dbt_internal_test