{{ config(
    materialized='table',
    unique_key='lost_reason_id',
    schema='pipedrive_mart',
    alias='dim_lost_reason'
) }}

with base as (
    select *
    from {{ ref('stg_lost_reason') }}
)

select
    lost_reason_id,
    lost_reason,
    current_timestamp::timestamp as loaded_at
from base
