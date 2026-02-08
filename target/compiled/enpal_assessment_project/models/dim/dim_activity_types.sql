with source as (
    select * from "postgres"."public_staging"."stg_activity_types"
)

select
    id as activity_type_id,          -- rename here
    activity_type as activity_type_name
from source