
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select deals_count
from "postgres"."public_marts"."rep_sales_funnel_monthly"
where deals_count is null



  
  
      
    ) dbt_internal_test