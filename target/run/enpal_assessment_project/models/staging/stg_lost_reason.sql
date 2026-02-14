
  create view "postgres"."public_pipedrive_staging"."stg_lost_reason__dbt_tmp"
    
    
  as (
    

with source as (
    select *
    from "postgres"."public"."fields"
)

select
    (value->>'id')::int as lost_reason_id,
    trim(value->>'label') as lost_reason_raw,
    trim(initcap(value->>'label')) as lost_reason   
from source
cross join lateral jsonb_array_elements(source.field_value_options::jsonb) as value
where lower(field_key) = 'lost_reason'
  );