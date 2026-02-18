-- Extract valid stage transitions and compute the first time
-- each deal entered a stage
with cleaned_stage_changes as (
  select
    dc.deal_id,
    dc.change_time,
    nullif(regexp_replace(dc.new_value, '[^0-9]', '', 'g'), '')::bigint as stage_id -- safely extract numeric stage id
  from {{ ref('stg_deal_changes') }} dc
  where dc.changed_field_key = 'stage_id'
    and nullif(dc.new_value,'') is not null
),
stage_changes as (
    select *
    from cleaned_stage_changes
    where stage_id is not null
),
first_entry as (
  select
    deal_id,
    stage_id,
    min(change_time) as entered_at
  from stage_changes
  group by deal_id,stage_id
)
select
  f.deal_id,
  f.stage_id,
  s.stage_name,
  f.entered_at
from first_entry f
left join {{ ref('stg_stages') }} s
  on f.stage_id = s.stage_id
