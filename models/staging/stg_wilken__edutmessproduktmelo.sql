WITH source AS (

    SELECT * FROM {{source('wilken', 'EDUTMESSPRODUKTMELO')}}

)



SELECT

    CAST(utmme_id AS BIGINT) AS utmme_id
    , CAST(utlv_id AS BIGINT) AS utlv_id
    , utmme_messprodukt AS utmme_messprodukt
    , utmme_refmelo AS utmme_refmelo
    , utmme_zaehlzeittyp AS utmme_zaehlzeittyp
    , utmme_zaehlzeit AS utmme_zaehlzeit
    , utmme_schwachlast_edicode AS utmme_schwachlast_edicode
    , utmme_angelegt AS utmme_angelegt
    , utmme_geaendert AS utmme_geaendert
    , utmme_notwmess_edicode AS utmme_notwmess_edicode
    , utmme_wertueberm_edicode AS utmme_wertueberm_edicode
    , utmme_art AS utmme_art

    -- Meta Data:
    , 'wilken' AS source
    , 'lackmann' AS hosting_provider
    , 'csv_upload' AS etl_type

FROM source
