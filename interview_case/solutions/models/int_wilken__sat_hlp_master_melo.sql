-- TASK 2a
--
-- Identifies the one melo a 55043 process is about. Grain: one row per utlv_id.
--
-- The master flag on the metering point cannot be trusted on its own:
--   - utlv_id 1002 reports two melos and flags BOTH as master
--   - utlv_id 1003 reports one melo and flags NONE as master
--   - utlv_id 1006 reports no metering points at all
-- melo_resolution documents which rule produced the value, so consumers can
-- decide whether they trust it.

with sat as (

    select
        utlv_id
        , melo_list
        , coalesce(agg_utzp_master_melo, []::varchar[]) as master_melo_list
    from {{ ref('int_wilken__sat_mn_55043') }}
)

, resolved as (

    select
        utlv_id
        , melo_list
        , master_melo_list

        , case
            -- exactly one melo carries the master flag: unambiguous
            when len(master_melo_list) = 1 then 'master_flag'
            -- several masters: fall back to a deterministic pick
            when len(master_melo_list) > 1 then 'multiple_masters_lowest_code'
            -- no master flag, but only one melo in the process: it can only be that one
            when len(master_melo_list) = 0 and len(melo_list) = 1 then 'single_melo_without_flag'
            when len(melo_list) = 0 then 'no_melo_reported'
            else 'ambiguous'
        end as melo_resolution

        , case
            when len(master_melo_list) = 1 then master_melo_list[1]
            when len(master_melo_list) > 1 then list_sort(master_melo_list)[1]
            when len(master_melo_list) = 0 and len(melo_list) = 1 then melo_list[1]
        end as melo

    from sat
)

select
    utlv_id
    , melo
    , melo_resolution
    , melo is not null as has_melo
    , melo_list
    , master_melo_list
    , len(melo_list) as melo_list_len
    , len(master_melo_list) as master_melo_list_len
from resolved
