-- Staging model for Pipedrive field metadata.
with source as (

    select * from {{ source('pipedrive', 'fields') }}

),

field_metadata as (

    -- Rename source keys to stable field naming.
    select
        id                         as field_id,
        field_key,
        name                       as field_name,
        field_value_options
    from source

)

select * from field_metadata
