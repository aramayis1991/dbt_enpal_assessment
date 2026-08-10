-- UTILMD message envelope. Grain: one row per utl_id.

with source as (

    select * from {{ ref('raw_utlnachricht') }}
)

, renamed as (

    select

        -- Data Columns:
        cast(utl_id as int) as utl_id
        , utl_nachrichtenreferenznr as utl_msgrefnr
        , try_cast(utl_sender_iln as bigint) as utl_sender_iln
        , try_cast(utl_empf_iln as bigint) as utl_recipient_iln
        , {{ mcr_parse_wilken_timestamp('utl_datum') }} as utl_date

        , case
            when try_cast(utl_eingehend as double) = 0 then 'ausgehende_nachricht'
            when try_cast(utl_eingehend as double) = 1 then 'eingehende_nachricht'
        end as utl_incoming_label

        -- Meta Data:
        , 'wilken' as source
        , 'csv_upload' as etl_type

    from source
)

select * from renamed
