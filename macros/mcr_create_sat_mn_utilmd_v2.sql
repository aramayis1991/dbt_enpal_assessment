{% macro mcr_create_sat_mn_utilmd_v2(hub_key_list = None, mn_number = None, edutl_nachricht_cols = None, edutl_vorgang_cols = None, edutl_zaehlpunkt_cols = None) %}

	{% set mn_number = mn_number 								| default('all', true) %} -- 55xxx and 11xxx are treated equivalently. Both are returned if either is passed here.
	{% set edutl_eddatei_cols = edutl_eddatei_cols 				| default(['dat_incoming', 'dat_incoming_label', 'dat_received_status', 'dat_received_status_label', 'dat_received'], true) %}
	{% set edutl_nachricht_cols = edutl_nachricht_cols 			| default(['utl_date', 'utl_date_utc', 'utl_incoming_label', 'utl_send_status_label', 'utl_receive_status_label',  'utl_created', 'utl_changed', 'utl_sender_iln'], true) %}
	{% set edutl_vorgang_cols 	= edutl_vorgang_cols 			| default(['utlv_status_in', 'utlv_status_out'], true) %}
	{% set edutl_vorgang_time_cols 	= edutl_vorgang_time_cols 	| default(['utlv_begin_on_primary', 'utlv_begin_on_secondary'], true) %}	-- there are many more time fields in the raw data that we're not currently using
	{% set edutl_zaehlpunkt_cols 	= edutl_zaehlpunkt_cols 	| default(['agg_utzp_meteringcode', 'agg_utzp_master_melo', 'agg_utzp_melo', 'agg_utzp_malo', 'agg_utzp_meteringcode_distinct', 'agg_utzp_master_melo_distinct', 'agg_utzp_melo_distinct', 'agg_utzp_malo_distinct', 'agg_utzp_melo_len', 'agg_utzp_malo_len', 'agg_utzp_melo_distinct_len', 'agg_utzp_malo_distinct_len'], true) %}


with edutl_eddatei as (
	SELECT
		dat_id,
		ctr_id,
		{{mcr_load_columns(edutl_eddatei_cols)}}

	FROM {{ref('stg_wilken__eddatei')}}
)

, edutl_nachricht as (
	SELECT
		dat_id,
		utl_id,
		{{mcr_load_columns(edutl_nachricht_cols)}}
	FROM {{ ref('stg_wilken__edutlnachricht') }}
)

, edutl_vorgang as (
	SELECT
		utlv_id,
		utl_id,
		utlv_type,
		{{mcr_load_columns(edutl_vorgang_cols)}},
		{{mcr_load_columns(edutl_vorgang_time_cols)}}
	FROM {{ ref('stg_wilken__edutlvorgang') }}
)

, edutl_zeitraum as (
    SELECT
        utvz_id,
        utlv_id,
        utvz_quality,
        utvz_timeperiod_id,
        utvz_usage_from_coalesce,
        utvz_usage_to_coalesce,
        utvz_created,
        utvz_changed
    FROM {{ ref('stg_wilken__edutlverwendungszeitraum') }}
	--WHERE utvz_quality != 'Z53'
)

, edutl_zaehlpunkt as (
	SELECT
		utlv_id,
        utzp_timeperiod_id,
		{{mcr_load_columns(edutl_zaehlpunkt_cols)}}
	FROM {{ ref('int_wilken__sat_hlp_edutl_zaehlpunkt') }}
)


, obis_melo as (

	SELECT
		utlv_id,
		utome_timeperiod_id,
		utome_information
	FROM {{ ref('int_wilken__sat_hlp_edutlvobismelo') }}
)

, messp_melo as (
	SELECT
		utlv_id, 
		utmme_information
	FROM {{ ref('int_wilken__sat_hlp_edutmessproduktmelo') }}
)

, messp_malo as (
	SELECT
		utlv_id, 
		utmma_information
	FROM {{ ref('int_wilken__sat_hlp_edutmessproduktmalo') }}
)

, melo_daten as (
	SELECT
		utmed_id,
		utlv_id,
		{{mcr_load_columns(melo_daten)}}
	FROM {{ref('stg_wilken__edutlvmelodaten')}}
)

, malo_daten as (
	SELECT
		utlv_id,
		utmad_type_label,
		utmad_timeperiod_id,
		malo_information,
	FROM {{ref('int_wilken__sat_hlp_edutlvmalodaten')}}
)


, match_eddatei_nachricht as (
	SELECT
		en.*,

		-- Load Ed Datein Data:
		{{mcr_load_columns(edutl_eddatei_cols)}}

	FROM edutl_eddatei as ed
	JOIN edutl_nachricht as en
		ON ed.dat_id = en.dat_id
)

, match_vorgang as (
    SELECT
        en.*,
        vo.utlv_id,
        utlv_type,
        {{mcr_load_columns(edutl_vorgang_cols)}},
		{{mcr_merge_timestamps(edutl_vorgang_time_cols)}}

    FROM match_eddatei_nachricht as en
    LEFT JOIN edutl_vorgang as vo
        ON en.utl_id = vo.utl_id
    {% if mn_number != 'all' %}	-- Filter for specific mn_number
		{% if mn_number[:2] == '55' or mn_number[:2] == '11' %}	-- 55xxx and 11xxx are treated equivalently. Both are returned if either is passed here.
			WHERE utlv_type = 55000 + {{mn_number[2:]}} OR utlv_type = 11000 + {{mn_number[2:]}}
		{% else %}
			WHERE utlv_type = {{mn_number}}	-- This case might be unnecessary
		{% endif %}
	{% endif %}
)

, match_zeitraum as (
    SELECT
        vo.*,
        zv.utvz_id,
        zv.utvz_quality,
        zv.utvz_timeperiod_id,
        zv.utvz_usage_from_coalesce,
        zv.utvz_usage_to_coalesce,
        zv.utvz_created,
        zv.utvz_changed
    FROM match_vorgang as vo
    LEFT JOIN edutl_zeitraum as zv
        ON vo.utlv_id = zv.utlv_id
)

, zpt_match as (
    SELECT
        zv.*,
       {{mcr_load_columns(edutl_zaehlpunkt_cols)}}
    FROM match_zeitraum as zv
    LEFT JOIN edutl_zaehlpunkt as zpt
        ON zv.utlv_id = zpt.utlv_id
        and (zv.utvz_timeperiod_id = zpt.utzp_timeperiod_id or zv.utvz_timeperiod_id is null) -- We need the NULL condition in case there is no Timeperiod Entry for the UTLV ID. That is / can be the case for old entries.
)




, obis_melo_match as (

SELECT

	na_vo.*,
	utome_information

FROM zpt_match as na_vo
LEFT JOIN obis_melo as ob_me
	ON na_vo.utlv_id = ob_me.utlv_id
	and (na_vo.utvz_timeperiod_id = ob_me.utome_timeperiod_id or na_vo.utvz_timeperiod_id is null) -- We need the NULL condition in case there is no Timeperiod Entry for the UTLV ID. That is / can be the case for old entries.
)


, melo_malo_daten_match as (

	SELECT
		omm.*,
		utmad_type_label,
		malo_information,

	FROM obis_melo_match as omm 
	LEFT JOIN malo_daten AS malo 
		ON malo.utlv_id = omm.utlv_id
		and (omm.utvz_timeperiod_id = malo.utmad_timeperiod_id or omm.utvz_timeperiod_id is null) -- We need the NULL condition in case there is no Timeperiod Entry for the UTLV ID. That is / can be the case for old entries.
)

, messp_melo_match as (

	SELECT 
		mmd.*, 
		mp_me.utmme_information
	FROM melo_malo_daten_match as mmd 
	LEFT JOIN messp_melo as mp_me 
		ON mmd.utlv_id = mp_me.utlv_id 
)

, messp_malo_match as (
	SELECT 
		mmm.*, 
		mp_ma.utmma_information
	FROM messp_melo_match as mmm 
	LEFT JOIN messp_malo as mp_ma 
		ON mmm.utlv_id = mp_ma.utlv_id 
)

, one_melo_one_malo as (	-- merge melo and malo into one field each. Each field is a list in case there are multiple

	SELECT

		dat_id,
		utl_id,
		utlv_id,
		--abn_id,
		utlv_type,

		utvz_id,
		utvz_quality,
		utvz_timeperiod_id,
		utvz_usage_from_coalesce,
		utvz_usage_to_coalesce,
		utvz_created,
        utvz_changed,



		{{mcr_load_columns(edutl_eddatei_cols)}},
		{{mcr_load_columns(edutl_nachricht_cols)}},
		{{mcr_load_columns(edutl_vorgang_cols)}},
		coalesce(utvz_usage_from_coalesce, utlv_begin_on) as utlv_begin_on,
		{{mcr_load_columns(edutl_zaehlpunkt_cols)}},


		utome_information,
		utmme_information,
		utmma_information,
		malo_information,

		-- aggregate one column for melo. Extracts all melos from utzp_master_melo, agg_utzp_melo, and utome_information.
		array_distinct(array_compact(array_flatten(
			array_construct_compact(
				--agg_utzp_master_melo,
				agg_utzp_melo
			)
		))) as melo_list,
		array_size(melo_list) as melo_list_len,

		-- aggregate one column for malo. Extracts all malos from agg_utzp_malo,  and malo_information.
		array_distinct(array_compact(array_flatten(
			array_construct_compact(
				transform(agg_utzp_malo, x -> cast(x as int)),		-- all entries get cast to int. Ideally, they should be ints from the beginning. I'm using cast so that an error is thrown if a malo is not an integer.
				transform(malo_information, x -> cast(x:utmad_refmalo as int))		
			)
		))) as malo_list,
		array_size(malo_list) as malo_list_len,

	FROM messp_malo_match
)



SELECT
	*
FROM one_melo_one_malo

{% endmacro %}
