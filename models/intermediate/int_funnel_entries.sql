{{ config(materialized='view') }}

-- Fallback: guarantees step 1 for every deal even without explicit stage_id=1 event
with deal_created as (
    select
        d.deal_id,
        1::int                          as stage_id,
        fvo.option_label                as step_label,
        '1'                             as funnel_step,
        d.created_at                    as entered_at
    from {{ ref('int_deals') }} d
    left join {{ ref('int_field_value_options') }} fvo
        on fvo.field_key = 'stage_id'
        and fvo.option_id = '1'
),

stage_entries as (
    select
        dc.deal_id,
        dc.field_new_value::int         as stage_id,
        fvo.option_label                as step_label,
        dc.field_new_value              as funnel_step,
        dc.changed_at                   as entered_at
    from {{ ref('stg_pipedrive__deal_changes') }} dc
    inner join {{ ref('int_field_value_options') }} fvo
        on fvo.field_key = 'stage_id'
        and fvo.option_id = dc.field_new_value
    where dc.field_key = 'stage_id'
),

activity_entries as (
    select
        a.deal_id,
        null::int                       as stage_id,
        at_.activity_type_name          as step_label,
        case at_.activity_type_name
            when 'Sales Call 1' then '2.1'
            when 'Sales Call 2' then '3.1'
        end                             as funnel_step,
        a.due_at                        as entered_at
    from {{ ref('stg_pipedrive__activity') }} a
    inner join {{ ref('int_deals') }} d
        on a.deal_id = d.deal_id
        and a.due_at >= d.created_at    -- exclude temporal anomalies
    inner join {{ ref('stg_pipedrive__activity_types') }} at_
        on a.activity_type = at_.type_key
    where at_.activity_type_name in ('Sales Call 1', 'Sales Call 2')
      and a.is_done = true              -- only completed activities
),

all_entries as (
    select * from deal_created
    union all
    select * from stage_entries
    union all
    select * from activity_entries
),

first_entries as (
    select
        deal_id,
        max(stage_id)       as stage_id,
        funnel_step,
        min(step_label)     as step_label,
        min(entered_at)     as first_entered_at
    from all_entries
    where funnel_step is not null
    group by deal_id, funnel_step
)

select
    deal_id,
    stage_id,
    funnel_step,
    step_label,
    first_entered_at,
    date_trunc('month', first_entered_at)::date as entry_month,
    date_part('year', first_entered_at)::int    as entry_year
from first_entries