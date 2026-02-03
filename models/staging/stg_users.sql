-- ==========================================================================
-- stg_users
--
-- Source: users (1,787 rows, static dimension)
--
-- WHY THIS MODEL EXISTS:
--   Typed boundary for the users dimension. Not consumed by any
--   intermediate model in the current deliverable — see below for why.
--
-- WHY IT'S NOT USED YET:
--   A sales rep dimension on the funnel dashboard would answer:
--     "How many deals did each rep move through each stage?"
--   But deal ownership is not 1:1. Of 1,995 deals, 501 are reassigned
--   at least once (up to 3 times). "Which rep owns this deal?" has no
--   single answer without a business rule:
--     - Latest owner at query time?
--     - Owner at the moment of each stage change?
--     - Rep assigned to each activity?
--   Each rule produces a different answer. None is specified in the
--   assessment brief, so we don't implement one. This model is here
--   for when that rule is defined — the typed boundary is ready,
--   no work needed on the source side.
-- ==========================================================================

select
    id,
    name,
    email

from {{ source('pipedrive_raw', 'users') }}