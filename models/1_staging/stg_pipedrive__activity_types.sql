{{ config(materialized='view') }}

with source as (
    select * from {{ source('pipedrive_raw', 'activity_types') }}
)

select
    cast(id as int) as activity_type_id,
    name as activity_type_name,
    cast(active = 'Yes' as boolean) as is_active,
    type as category
from source