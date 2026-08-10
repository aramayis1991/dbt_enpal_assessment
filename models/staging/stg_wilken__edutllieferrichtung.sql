-- TODO: is this model ever used?

WITH source AS (

    SELECT * FROM {{source('wilken', 'EDUTLLIEFERRICHTUNG')}})

, renamed AS (

    SELECT
        utlr_nr AS utdeldir_nr
        , utlr_bezeichnung AS utdeldir_common_name
        , utlr_edicode AS utdeldir_edicode
        , utlr_angelegt AS utdeldir_created
        , utlr_geaendert AS utdeldir_changed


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
