-- Intermediate model with current-state deal attributes from change history.

with deal_changes as (

    select * from {{ ref('bronze_deal_changes') }}

),

unique_deal as (

    select distinct deal_id from {{ ref('bronze_deal_changes') }}

),

deal_created as (

    select
        deal_id,
        min(new_value::timestamp)   as created_at
    from deal_changes
    where field_key = 'add_time'
    group by deal_id

),

latest_owner as (

    -- Most recent owner assignment per deal.
    select distinct on (deal_id)
        deal_id,
        new_value::int          as current_owner_user_id
    from deal_changes
    where field_key = 'user_id'
    order by deal_id, changed_at desc

),

latest_stage as (

    -- Most recent stage assignment per deal.
    select distinct on (deal_id)
        deal_id,
        new_value::int          as current_stage_id
    from deal_changes
    where field_key = 'stage_id'
    order by deal_id, changed_at desc

),

latest_lost_event as (

    -- Most recent lost reason event per deal.
    select distinct on (deal_id)
        deal_id,
        new_value               as lost_reason,
        changed_at              as lost_at
    from deal_changes
    where field_key = 'lost_reason'
    order by deal_id, changed_at desc

),

lost_reason_lookup as (

    select * from {{ ref('silver_lost_reason_lookup') }}

),

stages as (

    select * from {{ ref('bronze_stages') }}

),

deals as (

    -- Assemble one record per deal with current owner/stage and loss metrics.
    select
        dc.deal_id,
        dc.created_at,
        lo.current_owner_user_id,
        ls.current_stage_id,
        s.stage_name            as current_stage_name,
        ll.lost_reason_label    as lost_reason_name,
        lre.lost_reason is not null as is_lost,
        lre.lost_reason,
        lre.lost_at,
        case
            when lre.lost_at is not null and dc.created_at is not null
                then (lre.lost_at::date - dc.created_at::date)
        end                     as days_to_lost
    from unique_deal d
    left join deal_created dc
        on d.deal_id = dc.deal_id
    left join latest_owner lo
        on d.deal_id = lo.deal_id
    left join latest_stage ls
        on d.deal_id = ls.deal_id
    left join stages s
        on ls.current_stage_id = s.stage_id
    left join latest_lost_event lre
        on d.deal_id = lre.deal_id
    left join lost_reason_lookup ll
        on lre.lost_reason::int = ll.lost_reason_id

)

select * from deals
