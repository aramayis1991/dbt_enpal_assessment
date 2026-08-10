-- TEST: DISTINCT ON UTLV ID
-- The problem is that we can have more than 1 Melo (at the Moment up to 3 Melos) and more than 2 Malos
-- For the Melo there is a master / slave classification (utzp_master) in it. Nevertheless it is not unambiguous, since two melos can be identified as the master (e.g. utlv_id = 278407565).
-- The Malo is hard to solve.

{{ config(
    enabled = true
) }}



WITH pre AS (
    SELECT
        utlv_id
		, utzp_meteringcode
        , utzp_timeperiod_id
        , utzp_master_melo -- to be aggregated (filtered version of utzp_meteringcode)
		, meteringcode_len_33 AS utzp_melo -- to be aggregated (filtered version of utzp_meteringcode)
        , meteringcode_len_11 AS utzp_malo -- to be aggregated (filtered version of utzp_meteringcode)
        , utzp_meteringpoint_type
		, utzp_meteringpoint_type_label
    FROM {{ ref('stg_wilken__edutlvzaehlpunkt') }}
  --  WHERE utzp_melo is not null or utzp_malo is not null -- only melo and malo
    -- Do not rely on 'utzp_meteringpoint_type' as it may be null
    -- Instead, identify valid metering points using the following rules:
    -- - 'melo' must start with 'DE' and be exactly 33 characters long.
    -- - 'malo' must be exactly 11 digits and contain only numeric characters.
)


, agg_meteringcode AS (
    SELECT
        utlv_id
        , utzp_timeperiod_id


        , {{ mcr_agg_array_non_null('utzp_meteringcode','agg_utzp_meteringcode') }}
        , {{ mcr_agg_array_non_null('utzp_master_melo','agg_utzp_master_melo') }}
        , {{ mcr_agg_array_non_null('utzp_melo','agg_utzp_melo') }}
        , {{ mcr_agg_array_non_null('utzp_malo','agg_utzp_malo') }}

        , {{ mcr_agg_distinct_array_non_null('utzp_meteringcode','agg_utzp_meteringcode_distinct') }}
        , {{ mcr_agg_distinct_array_non_null('utzp_master_melo','agg_utzp_master_melo_distinct') }}
        , {{ mcr_agg_distinct_array_non_null('utzp_melo','agg_utzp_melo_distinct') }}
        , {{ mcr_agg_distinct_array_non_null('utzp_malo','agg_utzp_malo_distinct') }}


    FROM pre
    {{dbt_utils.group_by(2)}}
)

SELECT
    utlv_id
    , utzp_timeperiod_id
    , agg_utzp_meteringcode
    , agg_utzp_master_melo
    , agg_utzp_melo
    , agg_utzp_malo
    , agg_utzp_meteringcode_distinct
    , agg_utzp_master_melo_distinct
    , agg_utzp_melo_distinct
    , agg_utzp_malo_distinct
    , {{mcr_array_length('agg_utzp_melo') }} AS agg_utzp_melo_len
    , {{mcr_array_length('agg_utzp_malo') }} AS agg_utzp_malo_len
    , {{mcr_array_length('agg_utzp_melo_distinct') }} AS agg_utzp_melo_distinct_len
    , {{mcr_array_length('agg_utzp_malo_distinct') }} AS agg_utzp_malo_distinct_len
FROM agg_meteringcode
