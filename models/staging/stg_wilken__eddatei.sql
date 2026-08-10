WITH source AS (

    SELECT * FROM {{source('wilken', 'EDDATEI')}})

, renamed AS (

    SELECT

        -- Data Columns:
        dat_id AS dat_id
        , ctr_id AS ctr_id
        , dat_eingehend AS dat_incoming

        , CASE
            WHEN dat_eingehend = '1' THEN 'eingehende_nachricht'
            WHEN dat_eingehend = '0' THEN 'ausgehende_nachricht'
            ELSE NULL
        END AS dat_incoming_label

        , CAST(dat_versendestatus AS INT) AS dat_send_status

        , CASE
            WHEN dat_versendestatus = '0.0' THEN 'in_vorbereitung'
            WHEN dat_versendestatus = '1.0' THEN 'zur_versendung_freigegeben'
            WHEN dat_versendestatus = '2.0' THEN 'in_versendung_an_is_server'
            WHEN dat_versendestatus = '3.0' THEN 'in_versendung'
            WHEN dat_versendestatus = '4.0' THEN 'versendet_ohne_empfangsbestaetigung'
            WHEN dat_versendestatus = '5.0' THEN 'versendet_empfang_ungeprueft_bestaetigt'
            WHEN dat_versendestatus = '6.0' THEN 'versendet_empfang_bestaetigt'
            WHEN dat_versendestatus = '9.0' THEN 'abgelehnt'
            WHEN dat_versendestatus = '10.0' THEN 'nicht_freigegeben'
            WHEN dat_versendestatus = '11.0' THEN 'versendung_fehlgeschlagen_ahb_fehler'
            WHEN dat_versendestatus = '12.0' THEN 'versendung_fehlgeschlagen_mda'
            WHEN dat_versendestatus = '13.0' THEN 'versendung_abgebrochen'
            WHEN dat_versendestatus = '14.0' THEN 'kein_mapping'
            ELSE NULL
        END AS dat_send_status_label



        , dat_empfangsstatus AS dat_received_status

        , CASE
            WHEN dat_empfangsstatus = '0.0' THEN 'nachricht_konnte_keinem_mandanten_empfaenger_zugeordnet_werden'
            WHEN dat_empfangsstatus = '1.0' THEN 'nachricht_konnte_einem_mandanten_empfaenger_zugeordnet_werden'
            WHEN dat_empfangsstatus = '9.0' THEN 'abgelehnt'
            ELSE NULL
        END AS dat_received_status_label

        , {{ mcr_safe_string_to_timestamp('dat_versendet') }} AS dat_sent
        --dat_versendungab,
        , {{ mcr_safe_string_to_timestamp('dat_empfangen') }} AS dat_received
        --dat_test_knz,
        --dat_angelegt,
        --dat_geaendert,
        --dat_dateiname,
        --dat_version_nr,
        , dat_datenaustauschreferenz AS dat_data_exchange_reference
        --dat_invust_liste_gedruckt,
        --dat_invust_deckblatt_gedruckt,
        --at_original_dat_id,
        --dat_signatur,
        --dat_dateidatum,
        --dat_mscons_typ,


        , dat_sender_iln
        -- dat_sender_qualifier, 
        -- dat_sender_email, 
         
         
        -- dat_empf_iln        as dat_empf_iln,
        -- dat_empf_qualifier,
        -- dat_empf_email,

        -- dat_nachrichttyp,
         --dat_dateiname_filesystem,
        -- dat_fehlerkategorie,

        -- auf_id,
        -- dat_ohneahbpruefung,
        -- dat_erledigt,
        -- dat_dateiname_suchfeld,
        -- usr_id,
        -- dat_einmndnachricht,
        --dat_mieterstrom,
        --dat_handlingstatus,
        --dat_versandvorbereitet,
        --dat_initangelegt,
        --mht_id,
        --dat_dateidatum_utc,


        , {{dbt_utils.generate_surrogate_key(['dat_id'])}} AS hub_key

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
    WHERE TRY_CAST(dat_id AS INT) IS NOT NULL

)

SELECT * FROM renamed
