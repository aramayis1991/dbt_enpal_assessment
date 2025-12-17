with deal_changes as (
    select * from {{ ref('stg_pipedrive__deal_changes') }}
),

-- Getting the created timestamp of the deal
creations as (
    select 
        deal_id,
        changed_at as created_at
    from deal_changes
    where changed_field_key = 'add_time'
),

-- Getting the latest Owner for each deal
latest_owners as (
    select distinct on (deal_id)
        deal_id,
        cast(field_value as int) as owner_user_id
    from deal_changes
    where changed_field_key = 'user_id'
    order by deal_id, changed_at desc
),

-- Getting the latest Stage for each deal
latest_stages as (
    select distinct on (deal_id)
        deal_id,
        cast(field_value as int) as stage_id
    from deal_changes
    where changed_field_key = 'stage_id'
    order by deal_id, changed_at desc
),

-- Getting the latest Lost Reason for each deal
latest_lost_reasons as (
    select distinct on (deal_id)
        deal_id,
        cast(field_value as int) as lost_reason_id
    from deal_changes
    where changed_field_key = 'lost_reason'
    order by deal_id, changed_at desc
)

select
    c.deal_id,
    c.created_at,
    o.owner_user_id,
    s.stage_id,
    l.lost_reason_id
from creations c
left join latest_owners o on c.deal_id = o.deal_id
left join latest_stages s on c.deal_id = s.deal_id
left join latest_lost_reasons l on c.deal_id = l.deal_id
