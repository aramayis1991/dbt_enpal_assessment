
  
    

  create  table "postgres"."public_staging"."not_null_stg_activity_activity_id__dbt_tmp"
  
  
    as
  
  (
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select activity_id
from "postgres"."public_pipedrive_analytics_staging"."stg_activity"
where activity_id is null



  
  
      
    ) dbt_internal_test
  );
  