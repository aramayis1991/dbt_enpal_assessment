WITH source AS (

    SELECT * FROM {{source('wilken', 'EDUTLVERWENDUNGSZEITRAUM')}}

)

, renaming AS (

    SELECT

        CAST(utvz_id AS INT) AS utvz_id
        , CAST(utlv_id AS INT) AS utlv_id
        , utvz_qualitaet AS utvz_quality
        , CAST(utvz_zeitraumid AS INT) AS utvz_timeperiod_id

        , {{mcr_safe_string_to_timestamp('UTVZ_VERWENDUNGAB_UTC')}} AS utvz_usage_from_utc
        , {{mcr_safe_string_to_timestamp('UTVZ_VERWENDUNGAB_LOC')}} AS utvz_usage_from_loc
        , {{mcr_safe_string_to_timestamp('UTVZ_VERWENDUNGAB')}} AS utvz_usage_from
        , {{mcr_safe_string_to_timestamp('UTVZ_VERWENDUNGBIS_UTC')}} AS utvz_usage_to_utc
        , {{mcr_safe_string_to_timestamp('UTVZ_VERWENDUNGBIS_LOC')}} AS utvz_usage_to_loc
        , {{mcr_safe_string_to_timestamp('UTVZ_VERWENDUNGBIS')}} AS utvz_usage_to
        , {{mcr_safe_string_to_timestamp('UTVZ_ANGELEGT')}} AS utvz_created
        , {{mcr_safe_string_to_timestamp('UTVZ_GEAENDERT')}} AS utvz_changed

        -- Meta Data:
        , 'wilken' AS source
        , 'lackmann' AS hosting_provider
        , 'csv_upload' AS etl_type

    FROM source

)

SELECT
    *
    , COALESCE(utvz_usage_from_utc_reset, utvz_usage_from_loc, utvz_usage_from) AS utvz_usage_from_coalesce
    , COALESCE(utvz_usage_to_utc_reset, utvz_usage_to_loc, utvz_usage_to) AS utvz_usage_to_coalesce
FROM (
    SELECT
        *
        , {{mcr_correct_utc('utvz_usage_from_utc')}} AS utvz_usage_from_utc_reset
        , {{mcr_correct_utc('utvz_usage_to_utc')}} AS utvz_usage_to_utc_reset
    FROM renaming
)
