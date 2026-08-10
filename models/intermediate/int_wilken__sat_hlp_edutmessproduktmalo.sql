SELECT
    utlv_id
	, {{mcr_create_struct_array('utmma_information','utmma_refmalo', 'utmma_messprodukt', 'utmma_zaehlzeittyp', 'utmma_zaehlzeit', 'utmma_schwachlast_edicode','utmma_angelegt', 'utmma_geaendert', 'utmma_art') }}
FROM {{ref('stg_wilken__edutmessproduktmalo')}}
WHERE TRY_CAST(utmma_messprodukt AS BIGINT) IS NOT NULL OR utmma_messprodukt IS NULL
GROUP BY 1
