SELECT
    utlv_id
    , utoma_timeperiod_id
	, {{mcr_create_struct_array('utoma_information', 'utoma_typ', 'utoma_refmalo', 'meteringcode_len_33', 'meteringcode_len_11','utoma_obis', 'utoma_created') }}
FROM {{ref('stg_wilken__edutlvobismalo')}}
GROUP BY 1, 2
