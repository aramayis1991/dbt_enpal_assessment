with source as (
    select * 
    from "postgres"."public"."fields"
)

select
    id as field_id,
    field_key,
    name as field_name,
    field_value_options
from source