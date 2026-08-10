-- Test UNIQUE UTLV ID

WITH pre AS (
    SELECT
            utlv_id
			, utmad_timeperiod_id
			, utmad_type_label
			, utmad_refmalo
			, utmad_utdeldir_edicode
			, utmad_utdeldir_edicode_label
			, utdeldir_nr
			, utmad_created
			, utmad_changed
			, utmad_sup_mpid
			, prgg_nr

			-- Market Variables for PRGG NR:
			, utmad_basis_for_prediction_edicode
    		, utmad_prediction_edicode
    		, utmad_predtlp_edicode

			, {{mcr__create_agnostic_prgg_nr('utmad_basis_for_prediction_edicode', 'utmad_prediction_edicode', 'utmad_predtlp_edicode')}} -- output is: prgg__market_identifier

			, CASE
				WHEN utmad_utdeldir_edicode = 'Z07' THEN utmad_refmalo
				ELSE NULL
			END AS utmad_refmalo_bezug

			, CASE
				WHEN utmad_utdeldir_edicode = 'Z06' THEN utmad_refmalo
				ELSE NULL
			END AS utmad_refmalo_einspeisung
    FROM {{ref('stg_wilken__edutlvmalodaten')}}
)

, create_struct AS (
	SELECT
		utlv_id
		, utmad_timeperiod_id
		, utmad_type_label
		, {{ mcr_create_struct_array(
				'malo_information',
				'utmad_created',
				'utmad_refmalo',
				'utmad_utdeldir_edicode',
				'utmad_utdeldir_edicode_label',
				'prgg_nr',
				'utmad_basis_for_prediction_edicode',
				'utmad_prediction_edicode',
				'utmad_predtlp_edicode',
				'prgg__market_identifier',
				'utmad_sup_mpid'
			)
		}}
	FROM pre
	{{dbt_utils.group_by(n=3)}}
)

SELECT *
FROM create_struct
