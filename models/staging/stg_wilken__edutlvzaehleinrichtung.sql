
WITH source AS (
  SELECT * FROM {{ source('wilken', 'EDUTLVZAEHLEINRICHTUNG') }}
)

, renamed AS (
    SELECT
        utze_id
        , utlv_id
        , utze_zaehlernummer AS utze_meternumber
        , utze_smgw_nr AS utze_smgw_number
        , utze_zbfa_edicode
        , utze_zeitraumid AS utze_timeperiod_id
    FROM source
)

SELECT *
FROM renamed
