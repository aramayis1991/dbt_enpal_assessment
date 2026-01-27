{{ config(materialized='table') }}

select
  h.deal_id,
  h.stage_id,
  h.valid_from,
  h.valid_to,
  h.is_current,
  case
    when h.valid_to is null then null
    else (h.valid_to::date - h.valid_from::date)
  end as duration_days
from {{ ref('int_deal_stage_state_history') }} h