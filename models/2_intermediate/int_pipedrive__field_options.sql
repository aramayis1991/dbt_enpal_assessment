-- Turning the JSON field options into a joinable lookup table
with field_definitions as (
    select * from {{ ref('stg_pipedrive__fields') }}
    where field_key = 'lost_reason'
),

flattened_options as (
    select
        -- Extracting the 'id' and 'label' from the JSON array
        cast(json_option->>'id' as int) as option_id,
        json_option->>'label' as option_label
    from field_definitions,
    json_array_elements(field_value_options::json) as json_option
)

select * from flattened_options