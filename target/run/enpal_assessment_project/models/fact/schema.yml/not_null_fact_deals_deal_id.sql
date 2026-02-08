
  
    

  create  table "postgres"."public_analytics"."not_null_fact_deals_deal_id__dbt_tmp"
  
  
    as
  
  (
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select deal_id
from "postgres"."public_pipedrive_analytics_analytics"."fact_deals"
where deal_id is null



  
  
      
    ) dbt_internal_test
  );
  