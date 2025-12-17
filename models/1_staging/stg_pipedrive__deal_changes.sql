{{ config(materialized='view') }}

with source as (
    select * from {{ source('pipedrive_raw', 'deal_changes') }}
)

select
    cast(deal_id as int) as deal_id,
    cast(change_time as timestamp) as changed_at,
    changed_field_key,
    new_value as field_value
from source