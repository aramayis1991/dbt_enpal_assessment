
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  





with validation_errors as (

    select
        deal_id, stage_id
    from "postgres"."public_intermediate"."int_deal_stage_history"
    group by deal_id, stage_id
    having count(*) > 1

)

select *
from validation_errors



  
  
      
    ) dbt_internal_test