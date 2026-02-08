with source as (
    select * 
    from "postgres"."public"."deal_changes"
)

select
    deal_id,
    change_time::timestamp as change_time,
    changed_field_key,
    new_value
from source