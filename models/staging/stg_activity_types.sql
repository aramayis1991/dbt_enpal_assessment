-- ==========================================================================
-- stg_activity_types
--
-- Source: activity_types (4 rows, static lookup, never changes)
--
-- WHY THIS MODEL EXISTS:
--   Nothing needs casting or renaming here. The model exists because
--   int_sales_call_events joins to activity_types to resolve type codes
--   (meeting, sc_2) into friendly names (Sales Call 1, Sales Call 2)
--
--   It's also the single place to add casts or renames if the source
--   schema changes in the future — without touching intermediate.
-- ==========================================================================

select
    id::integer   as id,
    name          as name,
    active        as active,
    type          as type
from {{ source('pipedrive_raw', 'activity_types') }}
