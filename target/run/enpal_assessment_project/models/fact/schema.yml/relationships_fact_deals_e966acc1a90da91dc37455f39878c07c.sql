
  
    

  create  table "postgres"."public_analytics"."relationships_fact_deals_e966acc1a90da91dc37455f39878c__dbt_tmp"
  
  
    as
  
  (
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

with child as (
    select lost_reason_id as from_field
    from "postgres"."public_pipedrive_analytics_analytics"."fact_deals"
    where lost_reason_id is not null
),

parent as (
    select lost_reason_id as to_field
    from "postgres"."public_pipedrive_analytics_analytics"."dim_lost_reasons"
)

select
    from_field

from child
left join parent
    on child.from_field = parent.to_field

where parent.to_field is null



  
  
      
    ) dbt_internal_test
  );
  