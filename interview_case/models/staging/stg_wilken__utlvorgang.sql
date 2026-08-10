-- Process (Vorgang) inside a UTILMD message. Grain: one row per utlv_id.
-- utlv_pruefidentifikator is the message type; 55xxx and 11xxx are equivalent,
-- so 11043 has to be treated exactly like 55043.

with source as (

    select * from {{ ref('raw_utlvorgang') }}
)

, renamed as (

    select

        -- Data Columns:
        cast(utlv_id as int) as utlv_id
        , cast(utl_id as int) as utl_id
        , utlv_vorgangs_id
        , cast(utlv_pruefidentifikator as int) as utlv_type

        -- The primary begin date is missing on some processes and then only
        -- available in the utc variant, so both are kept and merged.
        , {{ mcr_parse_wilken_timestamp('utlv_beginn_zum') }} as utlv_begin_on_primary
        , {{ mcr_parse_wilken_timestamp('utlv_beginn_zum_utc') }} as utlv_begin_on_secondary
        , cast(
            coalesce(
                {{ mcr_parse_wilken_timestamp('utlv_beginn_zum') }}
                , {{ mcr_parse_wilken_timestamp('utlv_beginn_zum_utc') }}
            ) as date
        ) as utlv_begin_on

        , utlv_status_ein as utlv_status_in

        -- Meta Data:
        , 'wilken' as source
        , 'csv_upload' as etl_type

    from source
    where try_cast(utlv_id as int) is not null   -- the export contains unusable rows
)

select * from renamed
