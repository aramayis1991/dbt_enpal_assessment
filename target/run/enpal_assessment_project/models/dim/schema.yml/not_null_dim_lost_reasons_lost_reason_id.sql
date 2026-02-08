
  
    

  create  table "postgres"."public_analytics"."not_null_dim_lost_reasons_lost_reason_id__dbt_tmp"
  
  
    as
  
  (
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select lost_reason_id
from "postgres"."public_pipedrive_analytics_analytics"."dim_lost_reasons"
where lost_reason_id is null



  
  
      
    ) dbt_internal_test
  );
  