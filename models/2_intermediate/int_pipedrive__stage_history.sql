with stage_entries as (
    select
        deal_id,
        cast(field_value as int) as stage_id,
        min(changed_at) as entered_at
    from {{ ref('stg_pipedrive__deal_changes') }}
    where changed_field_key = 'stage_id'
    group by 1, 2
),

-- Adding the Sales Calls from the activities table
activity_entries as (
    select
        deal_id,
        case 
            when activity_type = 'meeting' then 1021 
            when activity_type = 'sc_2' then 1031
        end as stage_id,
        min(due_at) as entered_at
    from {{ ref('stg_pipedrive__activities') }}
    where activity_type in ('meeting', 'sc_2')
      and is_done is true
    group by 1, 2
),

all_events as (
    select * from stage_entries
    union all
    select * from activity_entries
),

stages as (
    select * from {{ ref('stg_pipedrive__stages') }}
)

select
    e.deal_id,
    e.stage_id,
    -- Labeling the custom activity steps
    case 
        when e.stage_id = 1021 then 'Step 2.1: Sales Call 1'
        when e.stage_id = 1031 then 'Step 3.1: Sales Call 2'
        else s.stage_name 
    end as stage_name,
    e.entered_at,
    date_trunc('month', e.entered_at) as funnel_month
from all_events e
left join stages s on e.stage_id = s.stage_id
