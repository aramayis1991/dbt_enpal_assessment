
  
    

  create  table "postgres"."public_analytics"."not_null_dim_users_user_id__dbt_tmp"
  
  
    as
  
  (
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select user_id
from "postgres"."public_pipedrive_analytics_analytics"."dim_users"
where user_id is null



  
  
      
    ) dbt_internal_test
  );
  