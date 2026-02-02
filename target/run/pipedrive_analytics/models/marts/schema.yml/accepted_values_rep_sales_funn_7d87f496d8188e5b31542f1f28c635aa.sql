
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

with all_values as (

    select
        funnel_step as value_field,
        count(*) as n_records

    from "postgres"."public_marts"."rep_sales_funnel_monthly"
    group by funnel_step

)

select *
from all_values
where value_field not in (
    '1.0','2.0','2.1','3.0','3.1','4.0','5.0','6.0','7.0','8.0','9.0'
)



  
  
      
    ) dbt_internal_test