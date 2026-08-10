-- Satellite for message type 55043 ("Anmeldung / Stammdatenaenderung MSB").
--
-- Grain: EXACTLY one row per process (utlv_id). Every 1:N relation is
-- pre-aggregated in a hlp_ model before it is joined, which is what keeps the
-- grain intact.
--
-- TASK 1 (part 2 of 2): the meter register information is attached through
-- int_wilken__hlp_zaehlwerk, which is already one row per utlv_id. Joining
-- stg_wilken__utlvzaehlwerk directly would multiply this model out to one row
-- per register.

with nachricht as (

    select
        utl_id
        , utl_msgrefnr
        , utl_date
        , utl_sender_iln
        , utl_recipient_iln
        , utl_incoming_label
    from {{ ref('stg_wilken__utlnachricht') }}
)

, vorgang as (

    select
        utlv_id
        , utl_id
        , utlv_type
        , utlv_vorgangs_id
        , utlv_begin_on
        , utlv_status_in
    from {{ ref('stg_wilken__utlvorgang') }}
    where utlv_type in (55043, 11043)   -- 11xxx and 55xxx are the same message type
)

, zaehlpunkt as (

    select * from {{ ref('int_wilken__hlp_zaehlpunkt') }}
)

, malodaten as (

    select * from {{ ref('int_wilken__hlp_malodaten') }}
)

, zaehlwerk as (

    select * from {{ ref('int_wilken__hlp_zaehlwerk') }}
)

, joined as (

    select
        vo.utlv_id
        , vo.utl_id
        , vo.utlv_type
        , vo.utlv_vorgangs_id
        , vo.utlv_begin_on
        , vo.utlv_status_in

        , na.utl_msgrefnr
        , na.utl_date
        , na.utl_sender_iln
        , na.utl_recipient_iln
        , na.utl_incoming_label

        , zp.agg_utzp_meteringcode
        , zp.agg_utzp_melo
        , zp.agg_utzp_malo
        , zp.agg_utzp_master_melo
        , zp.agg_utzp_melo_len
        , zp.agg_utzp_malo_len

        , md.malo_information

        , zw.zaehlwerk_information
        , zw.agg_utzw_meter_number
        , zw.agg_utzw_obis
        , zw.agg_utzw_meter_number_len
        , zw.agg_utzw_obis_len

    from vorgang as vo
    left join nachricht as na
        on vo.utl_id = na.utl_id
    left join zaehlpunkt as zp
        on vo.utlv_id = zp.utlv_id
    left join malodaten as md
        on vo.utlv_id = md.utlv_id
    left join zaehlwerk as zw    -- left join: not every process reports registers
        on vo.utlv_id = zw.utlv_id
)

, melo_malo_lists as (

    select
        *

        -- One list per location type, so downstream models have a single place
        -- to look. A process can legitimately carry more than one of each.
        , coalesce(agg_utzp_melo, []::varchar[]) as melo_list

        -- malos are reported in two places and both have to be taken into account
        , list_distinct(flatten([
            coalesce(agg_utzp_malo, []::varchar[])
            , coalesce(
                list_transform(
                    list_filter(malo_information, x -> x.utmad_refmalo is not null)
                    , x -> x.utmad_refmalo
                )
                , []::varchar[]
            )
        ])) as malo_list

    from joined
)

select
    *
    , len(melo_list) as melo_list_len
    , len(malo_list) as malo_list_len
from melo_malo_lists
