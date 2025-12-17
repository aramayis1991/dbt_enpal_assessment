{{ config(materialized='view') }}

with source as (
    select * from {{ source('pipedrive_raw', 'stages') }}
)

select
    cast(stage_id as int) as stage_id,
    stage_name
from source