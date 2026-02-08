
  
    

  create  table "postgres"."public_staging"."not_null_stg_deal_changes_deal_id__dbt_tmp"
  
  
    as
  
  (
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select deal_id
from "postgres"."public_pipedrive_analytics_staging"."stg_deal_changes"
where deal_id is null



  
  
      
    ) dbt_internal_test
  );
  