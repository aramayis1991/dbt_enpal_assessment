
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

with all_values as (

    select
        changed_field_key as value_field,
        count(*) as n_records

    from "postgres"."public"."deal_changes"
    group by changed_field_key

)

select *
from all_values
where value_field not in (
    'add_time','stage_id','user_id','lost_reason'
)



  
  
      
    ) dbt_internal_test