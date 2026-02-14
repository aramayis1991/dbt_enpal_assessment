
  create view "postgres"."public_pipedrive_staging"."stg_stage__dbt_tmp"
    
    
  as (
    

with source as (
    select *
    from "postgres"."public"."fields"
)

select
    (value->>'id')::int as stage_id,
    trim(value->>'label') as stage_name_raw,
    trim(initcap(value->>'label')) as stage_name
from source
cross join lateral jsonb_array_elements(source.field_value_options::jsonb) as value
where lower(field_key) = 'stage_id'
  );