
  
    

  create  table "postgres"."public_analytics"."relationships_fact_activities_bb635bef1d2d2b0505e63202__dbt_tmp"
  
  
    as
  
  (
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

with child as (
    select activity_type as from_field
    from "postgres"."public_pipedrive_analytics_analytics"."fact_activities"
    where activity_type is not null
),

parent as (
    select activity_type_name as to_field
    from "postgres"."public_pipedrive_analytics_analytics"."dim_activity_types"
)

select
    from_field

from child
left join parent
    on child.from_field = parent.to_field

where parent.to_field is null



  
  
      
    ) dbt_internal_test
  );
  