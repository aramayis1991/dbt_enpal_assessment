
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select first_entry_time
from "postgres"."public_intermediate"."int_deal_stage_history"
where first_entry_time is null



  
  
      
    ) dbt_internal_test