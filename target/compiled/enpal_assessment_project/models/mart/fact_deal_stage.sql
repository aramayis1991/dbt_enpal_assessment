

with source_data as (
    select
        md5(deal_id::text || '_' || change_time::text || '_' || (sdc.new_value)::text) as deal_change_id,   
        (sdc.new_value)::integer as stage_id,
        sdc.deal_id,
        sdc.change_time,
        ds.stage_name,
        current_timestamp as loaded_at        
    from "postgres"."public_pipedrive_staging"."stg_deal_change" as sdc
    left join "postgres"."public_pipedrive_mart"."dim_stage" as ds
        on (sdc.new_value)::integer = ds.stage_id
    where sdc.changed_field_key = 'stage_id'
)

select *
from source_data

    where deal_change_id not in (select deal_change_id from "postgres"."public_pipedrive_mart"."fact_deal_stage")
