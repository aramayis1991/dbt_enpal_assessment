
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select lost_reasonid
from "postgres"."public_pipedrive_staging"."stg_lost_reason"
where lost_reasonid is null



  
  
      
    ) dbt_internal_test