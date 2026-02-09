
  create view "postgres"."public_base"."base_stage_field_options__dbt_tmp"
    
    
  as (
    

select
    (option ->> 'id')::bigint     as stage_id,
    option ->> 'label'            as stage_name
from "postgres"."public_raw"."raw_fields",
     jsonb_array_elements(field_value_options) as option
where field_key = 'stage_id'
  );