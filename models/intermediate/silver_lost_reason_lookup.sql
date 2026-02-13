-- Lookup model for lost reason options extracted from field metadata.

with lost_reason_field as (

    select
        field_id,
        field_key,
        field_name,
        field_value_options
    from {{ ref('bronze_fields') }}
    where field_key = 'lost_reason'

),

options as (

    -- Expand JSON option arrays into one row per option value.
    select
        lrf.field_id,
        lrf.field_key,
        lrf.field_name,
        option_item
    from lost_reason_field lrf
    cross join lateral jsonb_array_elements(lrf.field_value_options) as option_item

)

select
    field_id,
    field_key,
    field_name,
    (option_item ->> 'id')::int                              as lost_reason_id,
    option_item ->> 'label'                                  as lost_reason_label
from options
