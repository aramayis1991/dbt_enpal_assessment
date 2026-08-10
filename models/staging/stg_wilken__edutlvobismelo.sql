WITH source AS (

    SELECT * FROM {{source('wilken', 'EDUTLVOBISMELO')}})

, renamed AS (

    SELECT
        utome_id
        , utlv_id AS utlv_id
        , utome_typ AS utome_typ
        , utome_refmelo
        , {{mcr_seperate_meteringcode_by_length('utome_refmelo', 'mc_33')}}
        , {{mcr_seperate_meteringcode_by_length('utome_refmelo', 'mc_11', 'false')}}
        , utome_obis
        , utome_schwachlast_edicode AS utome_lowload_edicode
        , utome_refzaenr AS utome_refmeternr
        -- utome_refmunr,
        , utome_vokomma AS utome_predecimal
        , utome_nachkomma AS utome_decimal
        , utome_bezeichnung AS utome_description
        , {{ mcr_safe_string_to_timestamp('utome_angelegt') }} AS utome_created
        , {{ mcr_safe_string_to_timestamp('utome_geaendert') }} AS utome_changed
        , utome_refsmg
        , utome_konfigurationsid AS utome_configuration_id
        , utome_zaehlzeit AS utome_counting_time
        , utome_zaehlzeitregister AS utome_counting_time_register
        , utome_zaehlzeittyp AS utome_counting_time_typ
        -- utome_wertegranu_edicode,
        -- utome_art,
         , utome_zeitraumid AS utome_timeperiod_id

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
