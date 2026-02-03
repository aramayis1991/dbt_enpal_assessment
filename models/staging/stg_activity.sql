-- ==========================================================================
-- stg_activity
--
-- Source: activity (4,579 rows, activity log)
--
-- WHY THIS MODEL EXISTS:
--   Boundary layer. No downstream model touches activity directly.
--   This is the single place to cast and rename raw columns so that
--   intermediate works with clean, typed data.
--
-- WHY WE DON'T FILTER HERE:
--   Staging is lossless. It answers "what does the raw data look like?"
--   not "which rows does this report need?" All 4 activity types pass
--   through. Filtering to sales calls only is a business-scope decision
--   — it belongs in int_sales_call_events.
--
-- WHAT WE DON'T DO HERE (and why):
--   - Filter to sales call types    → business scope, intermediate's job
--   - Compute activity_month        → business logic (month granularity),
--                                      used by one model, belongs there
--   - Join to activity_types/users  → enrichment, intermediate's job
--   - Infer funnel steps            → business logic, intermediate's job
--
-- NOTES:
--   - activity_id is not globally unique in the raw export (11 IDs appear
--     on two different deals). Do not test unique here.
-- ==========================================================================

select
    activity_id,
    deal_id,
    assigned_to_user,
    type                            as activity_type,
    done::boolean                   as is_done,
    due_to::timestamp               as due_to

from {{ source('pipedrive_raw', 'activity') }}