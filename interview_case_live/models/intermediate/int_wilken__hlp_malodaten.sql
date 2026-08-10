-- Helper: collapses the malo detail of a process into one row per utlv_id.
-- Every child row survives as a struct inside malo_information, so no
-- information is lost when the satellites attach it.

select
    utlv_id
    , {{ mcr_agg_struct_array(
            'malo_information'
            , 'utmad_refmalo'
            , 'utmad_utdeldir_edicode'
            , 'utmad_utdeldir_edicode_label'
            , 'utmad_prognose_edicode'
            , 'utmad_created'
        )
    }}
from {{ ref('stg_wilken__utlvmalodaten') }}
group by 1
