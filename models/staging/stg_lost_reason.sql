{{ config(
    materialized='view',
    schema='pipedrive_staging',
    alias='stg_lost_reason'
) }}

with source as (
    select *
    from {{ source('postgres_public', 'fields') }}
)

select
    (value ->> 'id')::int as lost_reason_id,
    (value ->> 'label') as lost_reason_raw,
    trim(initcap(value ->> 'label')) as lost_reason
from source
cross join
    lateral jsonb_array_elements(source.field_value_options::jsonb) as value
where lower(field_key) = 'lost_reason'
