

select
    funnel_step,
    stage_id,
    activity_type_id,
    '1900-01-01' as valid_from,
    '9999-12-31' as valid_to
from "postgres"."public"."lookup_funnel_step"