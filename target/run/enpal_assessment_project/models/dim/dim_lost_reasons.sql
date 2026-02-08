
  
    

  create  table "postgres"."public_analytics"."dim_lost_reasons__dbt_tmp"
  
  
    as
  
  (
    with source as (
    select *
    from "postgres"."public_staging"."stg_fields"
    where field_key = 'lost_reason'
),
expanded as (
    select
        json_array_elements(field_value_options::json) as option
    from source
)

select
    (option->>'id')::int as lost_reason_id,
    option->>'label' as lost_reason_name
from expanded
  );
  