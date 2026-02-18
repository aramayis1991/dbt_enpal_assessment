{{
    config(
        materialized='view'
    )
}}

with stage_transitions as (
    select
        dc.deal_id,
        dc.field_new_value::int         as stage_id,
        fvo.option_label                as stage_name,
        dc.changed_at                   as entered_at,
        lead(dc.changed_at) over (
            partition by dc.deal_id
            order by dc.changed_at
        )                               as exited_at
    from {{ ref('stg_pipedrive__deal_changes') }} dc
    inner join {{ ref('int_field_value_options') }} fvo
        on fvo.field_key = 'stage_id'
        and fvo.option_id = dc.field_new_value
    where dc.field_key = 'stage_id'
)

select
    deal_id,
    stage_id,
    stage_name,
    entered_at,
    exited_at,
    extract(epoch from (exited_at - entered_at)) / 86400.0  as time_in_stage_days
from stage_transitions
order by deal_id, entered_at
