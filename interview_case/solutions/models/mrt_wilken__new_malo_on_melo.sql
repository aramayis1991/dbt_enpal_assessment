-- TASK 3
--
-- Malos that show up on a 55173 for a melo that a 55043 already reported, but
-- that no 55043 for that melo ever mentioned. Grain: one row per
-- (utlv_id, melo, malo).
--
-- Two things make this more than a plain anti join:
--   1. melo_list and malo_list are lists, so both sides have to be unnested into
--      (melo, malo) pairs first. Unnesting both lists in the same select would
--      zip them element by element instead of pairing them up.
--   2. "already known" means known from ANY 55043 for that melo, not from the
--      closest or the latest one. utlv_id 2006 only becomes a false positive if
--      the comparison is limited to a single 55043 message.
--
-- A melo that no 55043 ever reported is excluded: without a 55043 baseline
-- there is nothing to call the malo new against (utlv_id 2004 is that case).

with sat_43 as (

    select
        utlv_id
        , melo_list
        , malo_list
    from {{ ref('int_wilken__sat_mn_55043') }}
)

, sat_73 as (

    select
        utlv_id
        , utlv_vorgangs_id
        , utl_msgrefnr
        , utl_date
        , utlv_begin_on
        , melo_list
        , malo_list
    from {{ ref('int_wilken__sat_mn_55173') }}
)

-- (melo, malo) pairs per 55043 process: one row per melo, one row per malo,
-- joined back on utlv_id to get the full pairing.
, melo_43 as (

    select utlv_id, unnest(melo_list) as melo
    from sat_43
)

, malo_43 as (

    select utlv_id, unnest(malo_list) as malo
    from sat_43
)

, known_pairs as (

    select distinct
        me.melo
        , ma.malo
    from melo_43 as me
    inner join malo_43 as ma
        on me.utlv_id = ma.utlv_id
)

-- the same pairing for the 55173 processes, keeping the message context
, melo_73 as (

    select utlv_id, unnest(melo_list) as melo
    from sat_73
)

, malo_73 as (

    select utlv_id, unnest(malo_list) as malo
    from sat_73
)

, candidate_pairs as (

    select
        s.utlv_id
        , s.utlv_vorgangs_id
        , s.utl_msgrefnr
        , s.utl_date
        , s.utlv_begin_on
        , me.melo
        , ma.malo
    from sat_73 as s
    inner join melo_73 as me
        on s.utlv_id = me.utlv_id
    inner join malo_73 as ma
        on s.utlv_id = ma.utlv_id
)

select
    cp.utlv_id
    , cp.utlv_vorgangs_id
    , cp.utl_msgrefnr
    , cp.utl_date
    , cp.utlv_begin_on
    , cp.melo
    , cp.malo as new_malo
from candidate_pairs as cp
where
    -- the melo has to be known from a 55043, otherwise there is no baseline
    exists (
        select 1
        from known_pairs as kp
        where kp.melo = cp.melo
    )
    -- and this exact pairing must never have appeared on a 55043
    and not exists (
        select 1
        from known_pairs as kp
        where kp.melo = cp.melo
          and kp.malo = cp.malo
    )
order by cp.utlv_id, cp.melo, cp.malo
