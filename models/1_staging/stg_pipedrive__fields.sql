{{ config(materialized='view') }}

with source as (
    select * from {{ source('pipedrive_raw', 'fields') }}
)

select
    cast(id as int) as field_id,
    field_key,
    name as field_name,
    field_value_options 
from source