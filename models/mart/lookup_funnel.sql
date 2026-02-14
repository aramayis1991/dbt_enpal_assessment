{{ config(
    materialized='table',
    schema='pipedrive_mart',
    alias='lookup_funnel'
) }}

select
    funnel_step,
    stage_id,
    activity_type_id,
    '1900-01-01' as valid_from,
    '9999-12-31' as valid_to
from {{ ref('lookup_funnel_step') }}
