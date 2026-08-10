-- TASK 1 (part 1 of 2)
--
-- Helper: collapses the meter registers of a process into one row per utlv_id.
-- The raw table ships duplicate register rows, so the input is deduplicated
-- before aggregating - otherwise the struct array contains the same register
-- twice.

with pre as (

    select distinct
        utlv_id
        , utzw_refmelo
        , utzw_meter_number
        , utzw_obis
        , utzw_predecimal
        , utzw_decimal
    from {{ ref('stg_wilken__utlvzaehlwerk') }}
)

, aggregated as (

    select
        utlv_id
        , {{ mcr_agg_struct_array(
                'zaehlwerk_information'
                , 'utzw_refmelo'
                , 'utzw_meter_number'
                , 'utzw_obis'
                , 'utzw_predecimal'
                , 'utzw_decimal'
            )
        }}
        , {{ mcr_agg_array('utzw_meter_number', 'agg_utzw_meter_number', distinct = true) }}
        , {{ mcr_agg_array('utzw_obis', 'agg_utzw_obis', distinct = true) }}
    from pre
    group by 1
)

select
    utlv_id
    , zaehlwerk_information
    , agg_utzw_meter_number
    , agg_utzw_obis
    , len(agg_utzw_meter_number) as agg_utzw_meter_number_len
    , len(agg_utzw_obis) as agg_utzw_obis_len
from aggregated
