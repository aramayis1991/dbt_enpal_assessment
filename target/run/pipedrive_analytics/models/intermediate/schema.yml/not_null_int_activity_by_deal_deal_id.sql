
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select deal_id
from "postgres"."public_intermediate"."int_activity_by_deal"
where deal_id is null



  
  
      
    ) dbt_internal_test