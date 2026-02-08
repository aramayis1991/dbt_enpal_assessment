
  
    

  create  table "postgres"."public_analytics"."not_null_dim_stages_stage_id__dbt_tmp"
  
  
    as
  
  (
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select stage_id
from "postgres"."public_pipedrive_analytics_analytics"."dim_stages"
where stage_id is null



  
  
      
    ) dbt_internal_test
  );
  