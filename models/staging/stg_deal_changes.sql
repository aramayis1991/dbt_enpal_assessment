-- ==========================================================================
-- stg_deal_changes
--
-- Source: deal_changes (15,406 rows, append-only event log)
--
-- WHY THIS MODEL EXISTS:
--   Boundary layer. No downstream model touches deal_changes directly.
--   This is the single place to cast raw columns so that intermediate
--   works with clean, typed data.
--
-- WHAT WE DON'T DO HERE (and why):
--   - Filter to stage_id events only → business logic, intermediate's job
--   - Cast new_value to integer      → only valid after filtering to
--                                       stage_id events, intermediate's job
--   - Compute event_month            → used by exactly one model, belongs there
-- ==========================================================================

select
    deal_id,
    change_time::timestamp              as change_time,
    changed_field_key,
    new_value

from {{ source('pipedrive_raw', 'deal_changes') }}