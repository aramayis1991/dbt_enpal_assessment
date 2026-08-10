WITH source AS (

    SELECT * FROM {{source('wilken', 'EDUTLVMELODATEN')}})

, renamed AS (

    SELECT

        -- Data Columns:
        CAST(utmed_id AS INT) AS utmed_id
        , CAST(utlv_id AS INT) AS utlv_id
        , utmed_refmelo
        -- utmed_abrmsb,
        -- utmed_msb_mpid,
        , mbt_id
        -- utmed_msb_alt_mpid,
        -- mbt_alt_id,
        -- utmed_spe_edicode,
        -- cast(spe_nr as int)             as voltagelevel_nr,
        -- utmed_gqu_edicode,
        -- gqu_nr,
        -- utmed_vwumfang_edicode,
        -- utmed_verlustfaktor,
        -- utmed_betriebszustand_edicode,
        -- bezu_nr,
        , {{ mcr_safe_string_to_timestamp('utmed_geaendert')}}  AS utmed_changed
        , {{ mcr_safe_string_to_timestamp('utmed_angelegt')}}   AS utmed_created
        -- utmed_msb_artl_edicode,
        -- utmed_primarympo_mpid,
        -- cast(mbt_grund_id as int) as mbt_grund_id,
        -- utmed_msb_eigenschaft,
        -- utmed_art,
         , utmed_zeitraumid AS utmed_timeperiod_id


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
