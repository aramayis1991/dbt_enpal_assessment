
WITH source AS (

    SELECT * FROM {{source('wilken', 'EDUTLVOBISMALO')}})

, renamed AS (

    SELECT
        utoma_id
        , utlv_id AS utlv_id
        , utoma_typ AS utoma_typ
        , CASE
            WHEN utoma_typ = '0' THEN 'obis_daten_der_marktlokation'
            WHEN utoma_typ = '1' THEN 'erforderliche_obis_daten_der_marktlokation'
            WHEN utoma_typ = '2' THEN 'obis_daten_der_marktlokation_der_beteiligten_marktrolle'
            ELSE NULL
        END AS utoma_type_label

        , utoma_refmalo
        , {{mcr_seperate_meteringcode_by_length('utoma_refmalo', 'mc_33')}}
        , {{mcr_seperate_meteringcode_by_length('utoma_refmalo', 'mc_11', 'false')}}
        , utoma_obis
        , utoma_schwachlast_edicode AS utoma_lowload_edicode
        -- utoma_stromverbrart_edicode,
        -- svba_nr,
        -- utoma_unterbrechbar_edicode,
        -- utoma_waermenutzung_edicode,
        -- waen_nr as heatuse_nr,
        , {{ mcr_safe_string_to_timestamp('utoma_angelegt') }} AS utoma_created
        , {{ mcr_safe_string_to_timestamp('utoma_geaendert') }} AS utoma_geaendert
        , utoma_zaehlzeit AS utoma_counting_time
        , utoma_zaehlzeitregister AS utoma_counting_time_register
        , utoma_zaehlzeittyp AS utoma_counting_time_typ
        -- utoma_wertegranu_edicode,
        -- utoma_art,
         , utoma_zeitraumid AS utoma_timeperiod_id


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
