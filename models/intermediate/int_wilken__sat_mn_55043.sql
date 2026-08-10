-- depends_on: {{ ref('stg_wilken__edutlnachricht') }}
-- depends_on: {{ ref('stg_wilken__edutlvorgang') }}
-- depends_on: {{ ref('stg_wilken__edutlvobismelo') }}
-- depends_on: {{ ref('stg_wilken__edutlvobismalo') }}


WITH mm AS (
{{
    mcr_create_sat_mn_utilmd_v2(
        hub_key_list = ['dat_id'],
        mn_number = '55043'
    )
}}
)


SELECT *
FROM mm
--WHERE rnk_melo_malo_utlv_begin_on = 1
