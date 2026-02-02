





with validation_errors as (

    select
        deal_id, stage_id
    from "postgres"."public_intermediate"."int_deal_stage_history"
    group by deal_id, stage_id
    having count(*) > 1

)

select *
from validation_errors


