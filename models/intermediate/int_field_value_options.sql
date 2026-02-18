{{ config(materialized='view') }}

select
    f.field_key,
    f.field_name,
    jsonb_array_elements(f.field_value_options) ->> 'id'    as option_id,
    jsonb_array_elements(f.field_value_options) ->> 'label'  as option_label
from {{ ref('stg_pipedrive__fields') }} f
where f.field_value_options is not null
  and jsonb_array_length(f.field_value_options) > 0