SELECT
    utlv_id
    , utome_timeperiod_id
	, {{mcr_create_struct_array('utome_information', 'utome_refmelo', 'meteringcode_len_33', 'meteringcode_len_11', 'utome_obis', 'utome_refmeternr', 'utome_predecimal', 'utome_decimal', 'utome_description', 'utome_created' ) }}
FROM {{ref('stg_wilken__edutlvobismelo')}}
GROUP BY 1, 2
