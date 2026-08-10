-- Helper: collapses the metering points of a process into one row per utlv_id,
-- so the satellites can attach them without fanning out.

with pre as (

    select
        utlv_id
        , utzp_meteringcode
        , utzp_melo
        , utzp_malo
        , utzp_master_melo
    from {{ ref('stg_wilken__utlvzaehlpunkt') }}
)

, aggregated as (

    select
        utlv_id
        , {{ mcr_agg_array('utzp_meteringcode', 'agg_utzp_meteringcode', distinct = true) }}
        , {{ mcr_agg_array('utzp_melo', 'agg_utzp_melo', distinct = true) }}
        , {{ mcr_agg_array('utzp_malo', 'agg_utzp_malo', distinct = true) }}
        , {{ mcr_agg_array('utzp_master_melo', 'agg_utzp_master_melo', distinct = true) }}
    from pre
    group by 1
)

select
    utlv_id
    , agg_utzp_meteringcode
    , agg_utzp_melo
    , agg_utzp_malo
    , agg_utzp_master_melo
    , len(agg_utzp_melo) as agg_utzp_melo_len
    , len(agg_utzp_malo) as agg_utzp_malo_len
    , len(agg_utzp_master_melo) as agg_utzp_master_melo_len
from aggregated
