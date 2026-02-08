
  
    

  create  table "postgres"."public_analytics"."unique_dim_activity_types_activity_type_id__dbt_tmp"
  
  
    as
  
  (
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

select
    activity_type_id as unique_field,
    count(*) as n_records

from "postgres"."public_pipedrive_analytics_analytics"."dim_activity_types"
where activity_type_id is not null
group by activity_type_id
having count(*) > 1



  
  
      
    ) dbt_internal_test
  );
  