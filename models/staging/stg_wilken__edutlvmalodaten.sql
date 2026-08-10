WITH source AS (

    SELECT * FROM {{source('wilken', 'EDUTLVMALODATEN')}})

, renamed AS (

    SELECT

        -- Data Columns:
        CAST(utmad_id AS INT) AS utmad_id
        , CAST(utlv_id AS INT) AS utlv_id
        , CAST(utmad_typ AS INT) AS utmad_type

        , CASE
            WHEN utmad_typ = '0' THEN 'daten_der_marktlokation'
            WHEN utmad_typ = '1' THEN 'dater_der_marktlokation_der_beteiligten_marktrolle'
            ELSE NULL
        END AS utmad_type_label


        , CAST(utmad_refmalo AS INT) AS utmad_refmalo
        , utmad_spezi_arbeit AS utmad_special_work
        , utmad_anlagenleistung AS utmad_system_power
        -- utmad_ange_arbeit,
        , utmad_jahresmenge AS utmad_anual_amount
        , utmad_kundenwert AS utmad_customer_value
        , utmad_vorjahresverbrauch AS utmad_prev_year_consumption
        , utmad_utlr_edicode AS utmad_utdeldir_edicode
        , CASE
            WHEN utmad_utlr_edicode = 'Z07' THEN 'Bezug'
            WHEN utmad_utlr_edicode = 'Z06' THEN 'Einspeisung'
            ELSE NULL
        END AS utmad_utdeldir_edicode_label


        , CAST(utlr_nr AS INT) AS utdeldir_nr
        , utmad_nbt_mpid AS utmad_so_mpid
        , CAST(nbt_id AS INT) AS nbt_id
        , utmad_lif_mpid AS utmad_sup_mpid
        , CAST(lif_id AS INT) AS lif_id
        , utmad_uenb_mpid AS utmad_tso_mpid
        , CAST(mpt_id AS INT) AS mpt_id
        , utmad_msb_mpid AS utmad_mpo_mpid
        , CAST(mbt_id AS INT) AS mbt_id
        , utmad_bilrelevanz_edicode AS utmad_accountingrelevance_edicode
        , utmad_rgz_edicode AS utmad_controlregion_edicode
        , rgz_id AS rgz_id
        , utmad_bilgebiet_edicode AS utmad_accountingarea_edicode
        , big_id AS big_id
        , utmad_mgb_edicode AS utmad_marketarea_edicode
        , mgb_id AS mgb_id
        , utmad_mgb2_edicode AS utmad_marketarea2_edicode
        , mgb2_id AS mgb2_id
        , utmad_verbraufteilung AS utmad_consumptiondistr
        , utmad_zrt_edicode AS utmad_timeseries_type_edicode
        -- cast(zrt_id as int)             as timeseries_id,
        , utmad_zrt_tlp_edicode AS utmad_tst_tlp_edicode
        , zrt_tlp_id AS zrt_tlp_id
        , utmad_spe_edicode AS utmad_voltagelevel_edicode
        -- spe_nr                          as voltagelevel_nr,
        , utmad_umsp_edicode AS utmad_chcur_edicode
        -- umsp_spe_nr                     as chcur_voltagelevel_nr,
        -- utmad_druckeb_edicode,   -- not relevant for electricity?!
        -- druck_spe_nr,   -- not relevant for electricity?!
        , utmad_messtech_edicode AS utmad_meastech_edicode
        , utmad_aggverantw_edicode AS utmad_aggregation_responsib_edicode
        , aggv_nr AS aggregation_responsib_nr
        , utmad_ba_aggverantw_edicode AS utmad_exchanged_aggregation_responsible_edicode
        , ba_aggv_nr AS exchanged_aggregation_responsib_nr
        , utmad_progbasis_edicode AS utmad_basis_for_prediction_edicode
        , utmad_prog_edicode AS utmad_prediction_edicode
        , utmad_progtlp_edicode AS utmad_predtlp_edicode
        , CAST(prgg_nr AS INT) AS prgg_nr
        , utmad_ba_progbasis_edicode AS utmad_exchanged_basis_for_prediction_edicode
        , utmad_ba_prog_edicode AS utmad_exchanged_prediction_edicode
        , utmad_ba_progtlp_edicode AS utmad_exchanged_predtlp_edicode
        , ba_prgg_nr AS exchanged_prgg_nr
        , utmad_wahlrechtprog_edicode AS utmad_choice_prediction_edicode
        , utmad_ezaa_edicode AS utmad_production_type_edicode
        , ezaa_nr AS production_type_nr
        -- utmad_gz_edicode
        , utmad_gfg_edicode AS utmad_casegroup_edicode
        , gfg_id AS gfg_id
        , utmad_nnv_edicode AS utmad_gridusagecontract_edicode
        , nnv_nr AS gridusagecontract_nr
        , utmad_nnzahler_edicode AS utmad_gridusagepayer_edicode
        , utmad_nnabrvariante_edicode AS utmad_gridusage_accounting_meth_edicode
        -- nnav_nr                         as gridusage_accounting_nr,
        -- utmad_nnabrgrundlage_edicode,
        -- nnag_nr,
        -- utmad_sgbetriebsmittel_edicode,
        -- utmad_empfverguetung_edicode,
        -- utmad_eas_edicode,
        -- eas_nr,
        -- utmad_landfoerderung,
        -- utmad_statusfernsteuer_edicode,
        , {{ mcr_safe_string_to_timestamp('utmad_angelegt') }}  AS utmad_created
        , {{ mcr_safe_string_to_timestamp('utmad_geaendert') }} AS utmad_changed
        -- utmad_versorgungsart_edicode,
        -- utmad_msb_artl_edicode,
        -- utmad_betriebszustand_edicode,
        -- utmad_abwicklungsmodell_edi,
        -- utmad_msb_eigenschaft,
        -- utmad_art,
         , utmad_zeitraumid AS utmad_timeperiod_id
        -- utmad_paketid,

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
    WHERE TRY_TO_NUMBER(utmad_refmalo) IS NOT NULL OR utmad_refmalo IS NULL     -- entries with a melo in the malo field are ignored. Entries with a null in the malo field are kept.

)

SELECT * FROM renamed
