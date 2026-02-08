with source as (
    select * 
    from "postgres"."public"."stages"
)

select
    stage_id,
    stage_name
from source