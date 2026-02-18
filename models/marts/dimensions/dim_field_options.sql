select
    field_id,
    field_key,
    field_name,
    option_id,
    option_label,
    case
        when option_id is null then 'free_form'
        else 'enum'
    end as field_type
from {{ ref('int_fields_flatten') }}
