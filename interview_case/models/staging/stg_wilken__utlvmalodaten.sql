-- Marktlokation (malo) detail of a process. Grain: several rows per utlv_id,
-- one per malo taking part in the process.
--
-- utmad_refmalo sometimes carries a melo by mistake, so the reference is
-- validated before it is used.

with source as (

    select * from {{ ref('raw_utlvmalodaten') }}
)

, renamed as (

    select

        -- Data Columns:
        cast(utmad_id as int) as utmad_id
        , cast(utlv_id as int) as utlv_id
        , {{ mcr_extract_meteringcode('utmad_refmalo', 'malo') }} as utmad_refmalo

        , utmad_utdeldir_edicode
        , case
            when utmad_utdeldir_edicode = 'Z06' then 'einspeisung'
            when utmad_utdeldir_edicode = 'Z07' then 'entnahme'
        end as utmad_utdeldir_edicode_label

        , utmad_prognose_edicode
        , {{ mcr_parse_wilken_timestamp('utmad_angelegt') }} as utmad_created

        -- Meta Data:
        , 'wilken' as source
        , 'csv_upload' as etl_type

    from source
)

select * from renamed
