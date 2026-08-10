WITH source AS (

    SELECT * FROM {{source('wilken', 'EDUTMESSPRODUKTMALO')}}

)



SELECT

    CAST(utmma_id AS BIGINT) AS utmma_id
    , CAST(utlv_id AS BIGINT) AS utlv_id
    , utmma_messprodukt AS utmma_messprodukt
    , utmma_refmalo AS utmma_refmalo
    , utmma_zaehlzeittyp AS utmma_zaehlzeittyp
    , utmma_zaehlzeit AS utmma_zaehlzeit
    , utmma_schwachlast_edicode AS utmma_schwachlast_edicode
    , utmma_angelegt AS utmma_angelegt
    , utmma_geaendert AS utmma_geaendert
    , utmma_art AS utmma_art

    -- Meta Data:
    , 'wilken' AS source
    , 'lackmann' AS hosting_provider
    , 'csv_upload' AS etl_type

FROM source
