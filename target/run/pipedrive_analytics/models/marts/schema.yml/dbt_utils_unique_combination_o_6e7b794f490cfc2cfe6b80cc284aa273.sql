
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  





with validation_errors as (

    select
        month, kpi_name, funnel_step
    from "postgres"."public_marts"."rep_sales_funnel_monthly"
    group by month, kpi_name, funnel_step
    having count(*) > 1

)

select *
from validation_errors



  
  
      
    ) dbt_internal_test