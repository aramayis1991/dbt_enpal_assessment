

with base as (
    select *
    from "postgres"."public_pipedrive_staging"."stg_lost_reason"
)

select
    lost_reason_id,
    lost_reason,
    current_timestamp::timestamp as loaded_at
from base