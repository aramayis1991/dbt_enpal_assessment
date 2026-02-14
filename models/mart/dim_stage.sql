{{ config(
    materialized='table',
    unique_key='stage_id',
    schema='pipedrive_mart',
    alias='dim_stage'
) }}

select
    stage_id,
    stage_name,
    current_timestamp::timestamp as loaded_at                                       
from {{ ref('stg_stage') }}