-- Staging model for pipeline stage dimension values.
with source as (

    select * from {{ source('pipedrive', 'stages') }}

),

stage_lookup as (

    -- Preserve source stage identifiers and names as-is.
    select
        stage_id,
        stage_name
    from source

)

select * from stage_lookup
