-- ==========================================================================
-- stg_stages
--
-- Source: stages (9 rows, static lookup, never changes)
--
-- WHY THIS MODEL EXISTS:
--   Boundary layer. Intermediate joins to this model (not the raw source)
--   when it needs to resolve a stage_id to a stage_name.
--   Even though this model does almost nothing, it enforces the rule:
--   no model downstream bypasses staging to hit a raw table.
--
-- WHY WE CAST stage_id:
--   stage_id is integer in the CSV. But whether Postgres stores it as
--   integer or text depends on how the CSV loader handles it. An explicit
--   cast here means downstream models can rely on stage_id being integer
--   regardless of loader behaviour. Staging guarantees the type.
-- ==========================================================================

select
    stage_id::integer as stage_id,
    stage_name

from {{ source('pipedrive_raw', 'stages') }}