with stage_changes as (
    select
        deal_id,
        new_value_num as stage_id,
        change_time
    from {{ ref('stg_pipedrive__deal_changes_dedup') }}
    where changed_field_key = 'stage_id'
      and new_value_num is not null
),
first_entry as (
    select
        deal_id,
        stage_id,
        min(change_time) as first_stage_time
    from stage_changes
    group by 1,2
)
select
    deal_id,
    stage_id,
    first_stage_time,
    date_trunc('month', first_stage_time)::date as month
from first_entry