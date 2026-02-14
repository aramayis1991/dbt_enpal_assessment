{{ config(
    materialized='view',
    schema='pipedrive_staging',
    alias='stg_deal_change'
) }}

--Distinct used to remove duplicate records
select distinct
    deal_id::int as deal_id,
    change_time::timestamp as change_time,
    changed_field_key as changed_field_key_raw,
    new_value,
    trim(lower(changed_field_key)) as changed_field_key
from {{ source('postgres_public', 'deal_changes') }}
