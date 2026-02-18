{{
    config(
        materialized='view'
    )
}}

select
    deal_id,
    change_time::timestamp  as changed_at,
    changed_field_key       as field_key,
    new_value               as field_new_value
from {{ source('pipedrive', 'deal_changes') }}
where deal_id is not null
  and change_time is not null
  and changed_field_key is not null
