{{ config(materialized='view') }}

with source as (
    select * from {{ source('pipedrive_raw', 'activity') }}
)

select
    cast(activity_id as int) as activity_id,
    type as activity_type,
    cast(assigned_to_user as int) as user_id,
    cast(deal_id as int) as deal_id,
    cast(done as boolean) as is_done,
    cast(due_to as timestamp) as due_at
from source