-- Metering points (Zaehlpunkte) reported by a process. Grain: several rows per
-- utlv_id, and the source system also ships exact duplicates.
--
-- utzp_zaehlpunkttyp is unreliable (frequently NULL), so melo and malo are
-- derived from the shape of the metering code instead.

with source as (

    select * from {{ ref('raw_utlvzaehlpunkt') }}
)

, renamed as (

    select

        -- Data Columns:
        cast(utzp_id as int) as utzp_id
        , cast(utlv_id as int) as utlv_id
        , utzp_meteringcode

        , {{ mcr_extract_meteringcode('utzp_meteringcode', 'melo') }} as utzp_melo
        , {{ mcr_extract_meteringcode('utzp_meteringcode', 'malo') }} as utzp_malo

        , utzp_zaehlpunkttyp as utzp_meteringpoint_type
        , case
            when utzp_zaehlpunkttyp = 'Z16' then 'malo'
            when utzp_zaehlpunkttyp = 'Z17' then 'melo'
        end as utzp_meteringpoint_type_label

        -- A melo can be flagged as the master of the process. The flag is not
        -- unambiguous: a process can carry several masters, or none at all.
        , coalesce(try_cast(utzp_master as double) = 1, false) as utzp_is_master
        , case
            when try_cast(utzp_master as double) = 1
                then {{ mcr_extract_meteringcode('utzp_meteringcode', 'melo') }}
        end as utzp_master_melo

        -- Meta Data:
        , 'wilken' as source
        , 'csv_upload' as etl_type

    from source
)

select * from renamed
