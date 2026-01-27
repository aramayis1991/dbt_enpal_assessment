-- Purpose: detects overlapping stage windows per deal
-- Important Note: Zero-length windows can occur when multiple stage changes share the same timestamp; we allow them but prevent negative windows and true overlaps.
-- Expected result: ZERO rows

with w as (
  select
    deal_id,
    stage_id,
    valid_from,
    coalesce(valid_to, timestamp '2999-12-31') as valid_to
  from {{ ref('int_deal_stage_state_history') }}
),
pairs as (
  select
    a.deal_id
  from w a
  join w b
    on a.deal_id = b.deal_id
   and (a.stage_id, a.valid_from, a.valid_to)
       <> (b.stage_id, b.valid_from, b.valid_to)
   -- strict overlap: must overlap with positive duration
   and greatest(a.valid_from, b.valid_from) < least(a.valid_to, b.valid_to)
)
select distinct deal_id
from pairs
