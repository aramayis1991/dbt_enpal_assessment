-- Registers (Zaehlwerke) of the meters reported by a process. Grain: several
-- rows per utlv_id, one per OBIS register, duplicates included.
--
-- Nothing downstream reads this model yet.

with source as (

    select * from {{ ref('raw_utlvzaehlwerk') }}
)

, renamed as (

    select

        -- Data Columns:
        cast(utzw_id as int) as utzw_id
        , cast(utlv_id as int) as utlv_id
        , {{ mcr_extract_meteringcode('utzw_refmelo', 'melo') }} as utzw_refmelo
        , utzw_zaehlernummer as utzw_meter_number
        , utzw_obis
        , try_cast(utzw_vorkomma as int) as utzw_predecimal
        , try_cast(utzw_nachkomma as int) as utzw_decimal
        , {{ mcr_parse_wilken_timestamp('utzw_angelegt') }} as utzw_created

        -- Meta Data:
        , 'wilken' as source
        , 'csv_upload' as etl_type

    from source
)

select * from renamed
