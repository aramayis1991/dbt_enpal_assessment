WITH source AS (

    SELECT * FROM {{source('wilken', 'EDUTLVORGANG')}})

, renamed AS (

    SELECT

        -- Data Columns:
        CAST(utlv_id AS INT) AS utlv_id
        , CAST(utl_id AS INT) AS utl_id
        , CAST(abn_id AS INT) AS abn_id
        , knd_id
     --   nnv_nr,
        , spe_nr_entnahme
        , spe_nr_messung
       -- lpr_id,
        , zvf_nr
       -- bik_id,
       -- rgz_id,
       -- vsa_nr,
        , utlv_vorgangs_id
        , utlv_referenz_id
        , utlv_jahresentnahme
     --   utlv_spezif_arbeit,
      --  utlv_spezif_arbeit_nt,
      --  utlv_spe_ent_edicode,
      --  utlv_spe_mes_edicode,
      --  utlv_verlustfaktor,
        , {{ mcr_safe_string_to_timestamp('utlv_beginn_zum') }} AS utlv_begin_on_primary,
      -- {{ mcr_safe_string_to_timestamp('utlv_aenderung_zum') }} AS utlv_aenderung_zum, 
      --   {{ mcr_safe_string_to_timestamp('utlv_ende_zum') }} AS utlv_ende_zum 

        , utlv_status_ein AS utlv_status_in
        , utlv_status_aus AS utlv_status_out
      --  utlv_faellig,

      --  utlv_kundenwert,
      --  utlv_jahreskapazitaet,
      --  utlv_naechsteablwoche_edi,
      --  utlv_naechsteabltag_edi,
      --  utlv_naechsteabltag_monat,
      --  utlv_naechsteabltag_tag,
      --  utlv_naechsteablwoche_von,
       -- utlv_naechsteablwoche_bis,
       -- utlv_fehlerkategorie,
       -- utlv_bilverfahren,
      --  cast(zrt_id as int) as zrt_id,
        , utlv_zrt_edicode
        , abti_nr
    --    utlv_abti_edicode,
    --    utlv_zbfa_edicode,
    --    utlv_leistungsbeginn,
    --    utlv_uebergabedatum,
    --    utlv_arbeit_tlp,
    --    utlv_msb_iln,
    --    utlv_msb_qualifier,
    --    cast(mbt_id as int) as  mbt_id,
    --    utlv_msb_grundzustaendig,
    --    utlv_mdl_iln,
    --    utlv_mdl_qualifier,
    --    mdl_id,
    --    utlv_mdl_grundzustaendig,
    --    utlv_lif_iln,
    --    utlv_lif_qualifier,
      --  lif_id,
      --  ord_id,
      --  big_id,
      --  auf_id,
        , CAST(utlv_pruefidentifikator AS INT) AS utlv_type
     --   utlv_leistungsbeginn_utc,
     --   utlv_uebergabedatum_utc,
      , {{ mcr_correct_utc(mcr_safe_string_to_timestamp('utlv_beginn_zum_utc')) }} AS utlv_begin_on_secondary -- After the correction, this date matches utlv_begin_on and is no longer in utc. However, sometimes only this date is not null.
     {# {{ mcr_safe_string_to_timestamp('utlv_aenderung_zum_utc') }} AS utlv_aenderung_zum_utc, #}
     {# {{ mcr_safe_string_to_timestamp('utlv_ende_zum_utc') }} AS utlv_ende_zum_utc #}
    ---    utlv_vertragsende_knd_utc,
     --   utlv_vertragsende_lif_utc,
     --   utlv_ende_zum_nt_utc,
      --  utlv_bilanzbeginn_utc,
      --  utlv_bilanzende_utc,
      --  utlv_lieferbeginn_bearb_utc,
      --  utlv_naechste_bearb_utc,
      --  utlv_verwendung_ab_utc,
      --  utlv_verwendung_bis_utc,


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
    WHERE TRY_CAST(utlv_id AS INT) IS NOT NULL

)

SELECT * FROM renamed
