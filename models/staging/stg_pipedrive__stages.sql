{{
    config(
        materialized='view'
    )
}}

select
    stage_id,
    trim(stage_name) as stage_name
from {{ source('pipedrive', 'stages') }}
