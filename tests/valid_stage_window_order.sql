-- Purpose: detects invalid stage windows (flags only negative durations - not zero durations)

select
  deal_id,
  stage_id,
  valid_from,
  valid_to
from {{ ref('int_deal_stage_state_history') }}
where valid_to is not null
  and valid_from > valid_to