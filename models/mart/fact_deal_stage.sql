{{ config(
    materialized='incremental',
    unique_key='deal_change_id', 
    schema='pipedrive_mart',
    alias='fact_deal_stage'
) }}

with source_data as (
    select
        md5(deal_id::text || '_' || change_time::text || '_' || (sdc.new_value)::text) as deal_change_id,   
        (sdc.new_value)::integer as stage_id,
        sdc.deal_id,
        sdc.change_time,
        ds.stage_name,                              --With increment load this will not update to the latest stage_name. Solution, full refresh.
        current_timestamp as loaded_at        
    from {{ ref('stg_deal_change') }} as sdc
    left join {{ ref('dim_stage') }} as ds
        on (sdc.new_value)::integer = ds.stage_id
    where sdc.changed_field_key = 'stage_id'
)

select *
from source_data
{% if is_incremental() %}
    where deal_change_id not in (select deal_change_id from {{ this }})
{% endif %}