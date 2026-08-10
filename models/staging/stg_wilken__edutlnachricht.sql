WITH source AS (

    SELECT * FROM {{source('wilken', 'EDUTLNACHRICHT')}})

, renamed AS (

    SELECT

        -- Data Columns:
        CAST(utl_id AS INT) AS utl_id

        , ukat_nr AS ucat_nr

        , utl_nachrichtenreferenznr AS utl_msgrefnr
        , utl_nachrichtnr AS utl_msgnr

        , {{ mcr_safe_string_to_timestamp('utl_datum') }} AS utl_date

       -- utl_utc_abweichung,
        --utl_zeitraum_jahr,
        --utl_zeitraum_monat,
        --utl_rv_nr,
        --utl_rv_datum,


        , TRY_CAST(utl_sender_iln AS BIGINT) AS utl_sender_iln
        --utl_sender_is_vdew,

        , TRY_CAST(utl_empf_iln AS BIGINT) AS utl_recipient_iln

       -- utl_empf_is_vdew,

        , CAST(utl_eingehend AS INT) AS utl_incoming

        , CASE
            WHEN utl_eingehend = '0.0' THEN 'ausgehende_nachricht'
            WHEN utl_eingehend = '1.0' THEN 'eingehende_nachricht'
            ELSE NULL
        END AS utl_incoming_label


        , utl_versendestatus AS utl_send_status

        , CASE
            WHEN utl_versendestatus = '0.0' THEN 'in_vorbereitung'
            WHEN utl_versendestatus = '1.0' THEN 'zur_versendung_freigegeben'
            WHEN utl_versendestatus = '2.0' THEN 'in_versendung_an_is_server'
            WHEN utl_versendestatus = '3.0' THEN 'in_versendung'
            WHEN utl_versendestatus = '4.0' THEN 'versendet_ohne_empfangsbestaetigung'
            WHEN utl_versendestatus = '5.0' THEN 'versendet_empfang_ungeprueft_bestaetigt'
            WHEN utl_versendestatus = '6.0' THEN 'versendet_empfang_bestaetigt'
            WHEN utl_versendestatus = '9.0' THEN 'abgelehnt'
            ELSE NULL
        END AS utl_send_status_label


        , utl_empfangsstatus AS utl_receive_status

        , CASE
            WHEN utl_empfangsstatus = '0.0' THEN 'nachricht_konnte_keinem_mandanten_empfaenger_zugeordnet_werden'
            WHEN utl_empfangsstatus = '1.0' THEN 'nachricht_konnte_einem_mandanten_empfaenger_zugeordnet_werden'
            ELSE NULL
        END AS utl_receive_status_label

        , utl_versendet AS utl_sent
        , utl_versendungab AS utl_send_from
        , utl_empfangen AS utl_received
        , {{ mcr_safe_string_to_timestamp('utl_angelegt') }}   AS utl_created
        , {{ mcr_safe_string_to_timestamp('utl_geaendert') }}  AS utl_changed
      --  utl_test_knz,
      --  utl_dateiname,
      --  utl_version_nr,
      --  utl_originalutl_id,
        , ene_id
       -- utl_dateiaustauschreferenz,   -- deprecated. not used in code
        , utl_fehlerkategorie AS utl_errorcat
        -- ape_id,
        , ctr_id AS ctr_id
        , utl_empf_email AS utl_rec_email
        , utl_sender_email
        , CAST(dat_id AS INT) AS dat_id
        -- auf_id,
        , utl_listennr AS utl_listnr
        , utl_datum_utc AS utl_date_utc


        -- Meta Data:
        , 'wilken' AS source
        , 'lackmann' AS hosting_provider
        , 'csv_upload' AS etl_type



       -- Dbt Snapshot Loading Columns:
        -- dbt_scd_id,
        -- dbt_updated_at,
        -- dbt_valid_from,
        -- dbt_valid_to


    FROM source

)

SELECT * FROM renamed
