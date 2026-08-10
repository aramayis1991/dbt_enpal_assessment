SELECT
    utlv_id
	, {{mcr_create_struct_array('utmme_information','utmme_refmelo', 'utmme_messprodukt', 'utmme_zaehlzeittyp', 'utmme_zaehlzeit', 'utmme_schwachlast_edicode','utmme_angelegt', 'utmme_geaendert', 'utmme_notwmess_edicode', 'utmme_wertueberm_edicode', 'utmme_art') }}
FROM {{ref('stg_wilken__edutmessproduktmelo')}}
GROUP BY 1
