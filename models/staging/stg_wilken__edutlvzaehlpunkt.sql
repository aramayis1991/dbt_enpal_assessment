WITH source AS (

    SELECT * FROM {{source('wilken', 'EDUTLVZAEHLPUNKT')}})

, renamed AS (

    SELECT

        -- Data Columns:
        CAST(utzp_id AS INT) AS utzp_id
        , CAST(utlv_id AS INT) AS utlv_id    -- connection to edutlprocess
        , CAST(zpt_id AS INT) AS zpt_id      -- connection to enzaepunkt. remains german.
        , CAST(mes_id AS INT) AS mes_id       -- connection to enmesseinheit. remains. german
        , utzp_meteringcode
        , {{mcr_seperate_meteringcode_by_length('utzp_meteringcode', 'mc_33', 'false')}}
        , {{mcr_seperate_meteringcode_by_length('utzp_meteringcode', 'mc_11', 'true')}}

        -- utzp_jahresmenge,
        -- utzp_kundenwert,
        -- utzp_arbeit_tlp,
        -- utzp_spezif_arbeit,
        -- utzp_maximalleistung,
        -- utzp_vorjahresverbrauch,
        -- utzp_erzeugungsanteil,
        -- eas_nr,
        /*
        utzp_eas_edicode,

        case
            when utzp_eas_edicode = 'Z18' then 'vollverguetung'
            when utzp_eas_edicode = 'Z19' then 'direktvermarktung_mit_marktpraemie'
            when utzp_eas_edicode = 'Z20' then 'direktvermarktung_mit_gruenstromprivileg'
            when utzp_eas_edicode = 'Z21' then 'sonstige_direktvermarktung'
            when utzp_eas_edicode = 'Z22' then 'nicht_zur_eeg_verguetung_angemeldet'
            else null
        end as utzp_eas_edicode_label
        */


        , utzp_zaehlpunkttyp AS utzp_meteringpoint_type -- may be null

        , CASE
            WHEN utzp_zaehlpunkttyp = 'Z16' THEN 'malo'
            WHEN utzp_zaehlpunkttyp = 'Z17' THEN 'melo'
            WHEN utzp_zaehlpunkttyp = 'Z18' THEN 'nelo'
            WHEN utzp_zaehlpunkttyp = 'Z20' THEN 'technische_ressource'
            WHEN utzp_zaehlpunkttyp = 'Z30' THEN 'parent'
            WHEN utzp_zaehlpunkttyp = 'Z31' THEN 'child'
            WHEN utzp_zaehlpunkttyp = 'Z32' THEN 'lieferantensummenzeitreihen'
            ELSE NULL
        END AS utzp_meteringpoint_type_label, 


        -- utzp_zrt_edicode,
        -- cast(zrt_id as int) as zrt_id,
        -- utzp_zrt_tlp_edicode,
        -- zrt_id_tlp,
        /*
        utzp_spe_edicode,
        , case
            when utzp_spe_edicode = 'E03' then 'Hoechstspannung'
            when utzp_spe_edicode = 'E04' then 'Hochspannung'
            when utzp_spe_edicode = 'E05' then 'Mittelspannung'
            when utzp_spe_edicode = 'E06' then 'Niederspannung'
            else null
        end as utzp_spe_edicode_label,
        */


        -- cast(spe_nr as int) as voltagelevel_nr,
        -- utzp_verlustfaktor,
        -- {{ mcr_safe_string_to_timestamp('utzp_angelegt') }} AS utzp_angelegt, 
        -- {{ mcr_safe_string_to_timestamp('utzp_geaendert') }} AS utzp_changed 
        /*
        utzp_smpr_edicode,
        utzp_ezaa_edicode,
        ezaa_nr as production_type_nr,
        utzp_anlagenleistung,
        utzp_meteringpoint_type_exchanged,
        */

        , CAST(mlk_id AS INT) AS mlk_id

        /*
        , utzp_spe_ent_edicode
        , spe_nr_entnahme
        , utzp_messtech_edicode,
        utzp_wahlrechtbil_edicode,
        utzp_mwuemalo_edicode,
        utzp_mwuemess_edicode,
        utzp_mwuemess_einsp_edicode,
        mwue_nr_malo,
        mwue_nr_mess,
        mwue_nr_messeinsp,
        cast(utzp_typ as int) as utzp_typ
        , case
            when utzp_typ = '0' then 'meldepunkt'
            when utzp_typ = '1' then 'zukuenftiger_meldepunkt'
            else null
        end as utzp_typ_label,
        utzp_master,
        */

        , CASE
            WHEN utzp_master = 1 AND (utzp_zaehlpunkttyp = 'Z17' OR utzp_meteringcode LIKE 'DE%') THEN utzp_meteringcode
            ELSE NULL
        END AS utzp_master_melo

        /*
        utzp_zuo_lokation,
        nlk_id,
        sre_id,
        tre_id,
        */
       , CAST(utzp_zeitraumid AS INT) AS utzp_timeperiod_id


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
