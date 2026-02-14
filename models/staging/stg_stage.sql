{{ config(
    materialized='view',
    schema='pipedrive_staging',
    alias='stg_stage'
) }}

with source as (
    select *
    from {{ source('postgres_public', 'fields') }}
)

select
    (value ->> 'id')::int as stage_id,
    (value ->> 'label') as stage_name_raw,
    trim(initcap(value ->> 'label')) as stage_name
from source
cross join
    lateral jsonb_array_elements(source.field_value_options::jsonb) as value
where lower(field_key) = 'stage_id'
