{{ config(materialized='view') }}

with add_time as (
    select
        deal_id,
        min(changed_at) as created_at
    from {{ ref('stg_pipedrive__deal_changes') }}
    where field_key = 'add_time'
    group by deal_id
),

stage as (
    select distinct on (deal_id)
        deal_id,
        field_new_value      as stage_id_raw,
        field_new_value::int as current_stage_id,
        changed_at           as stage_changed_at
    from {{ ref('stg_pipedrive__deal_changes') }}
    where field_key = 'stage_id'
    order by deal_id, changed_at desc
),

owner as (
    select distinct on (deal_id)
        deal_id,
        field_new_value::int as current_user_id,
        changed_at           as owner_changed_at
    from {{ ref('stg_pipedrive__deal_changes') }}
    where field_key = 'user_id'
    order by deal_id, changed_at desc
),

lost_reason as (
    select distinct on (deal_id)
        deal_id,
        field_new_value      as lost_reason_id,
        changed_at           as lost_at
    from {{ ref('stg_pipedrive__deal_changes') }}
    where field_key = 'lost_reason'
    order by deal_id, changed_at desc
)

select
    t.deal_id,
    t.created_at,

    s.current_stage_id,
    s.stage_changed_at,
    stage_opt.option_label              as current_stage_name,

    o.current_user_id,
    o.owner_changed_at,
    u.user_name                         as current_owner_name,

    l.lost_reason_id,
    lost_opt.option_label               as lost_reason_name,
    l.lost_at,
    case when l.lost_reason_id is not null then true else false end as is_lost

from add_time t
left join stage s
    on t.deal_id = s.deal_id
left join owner o
    on t.deal_id = o.deal_id
left join lost_reason l
    on t.deal_id = l.deal_id
left join {{ ref('int_field_value_options') }} stage_opt
    on stage_opt.field_key = 'stage_id'
    and stage_opt.option_id = s.stage_id_raw
left join {{ ref('int_field_value_options') }} lost_opt
    on lost_opt.field_key = 'lost_reason'
    and lost_opt.option_id = l.lost_reason_id
left join {{ ref('stg_pipedrive__users') }} u
    on u.user_id = o.current_user_id