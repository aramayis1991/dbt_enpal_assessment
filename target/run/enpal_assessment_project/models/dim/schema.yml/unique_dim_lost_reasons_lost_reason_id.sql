
  
    

  create  table "postgres"."public_analytics"."unique_dim_lost_reasons_lost_reason_id__dbt_tmp"
  
  
    as
  
  (
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

select
    lost_reason_id as unique_field,
    count(*) as n_records

from "postgres"."public_pipedrive_analytics_analytics"."dim_lost_reasons"
where lost_reason_id is not null
group by lost_reason_id
having count(*) > 1



  
  
      
    ) dbt_internal_test
  );
  