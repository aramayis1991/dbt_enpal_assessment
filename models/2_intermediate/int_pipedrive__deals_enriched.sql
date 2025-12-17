with deals as (
    select * from {{ ref('int_pipedrive__deals_pivoted') }}
),

users as (
    select * from {{ ref('stg_pipedrive__users') }}
),

stages as (
    select * from {{ ref('stg_pipedrive__stages') }}
),

lost_reason_lookup as (
    select * from {{ ref('int_pipedrive__field_options') }}
)

select
    d.deal_id,
    d.created_at,
    u.user_name as owner_name,
    s.stage_name last_stage_name,
    l.option_label as lost_reason_label,
    -- Categorizing status based on the presence of a lost reason or the stage name
    case 
        when d.lost_reason_id is not null then 'Lost'
        when s.stage_name in (
            'Closing', 
            'Implementation/Onboarding', 
            'Follow-up/Customer Success',
            'Renewal/Expansion'
        ) then 'Won'
        else 'Open'
    end as deal_status
from deals d
left join users u on d.owner_user_id = u.user_id
left join stages s on d.stage_id = s.stage_id
left join lost_reason_lookup l on d.lost_reason_id = l.option_id