{{
    config(
        materialized='view'
    )
}}

select
    id               as field_id,
    trim(field_key)  as field_key,
    trim(name)       as field_name,
    field_value_options
from {{ source('pipedrive', 'fields') }}
