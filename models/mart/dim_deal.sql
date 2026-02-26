{{ config(
    materialized='table',
    unique_key='deal_id',
    schema='pipedrive_mart',
    alias='dim_deal'
) }}

with deal as (
    select
        deal_id,
        min(new_value)::timestamp as deal_created_at
    from {{ ref('stg_deal_change') }}
    where changed_field_key = 'add_time'
    group by deal_id
),

deal_lost_reason as (
    select
        deal_id,
        new_value::int,
        row_number() over (
            partition by deal_id
            order by change_time desc
        ) as rn
    from {{ ref('stg_deal_change') }}
    where changed_field_key = 'lost_reason'
),

deal_owner as (
    select
        deal_id,
        new_value,
        row_number() over (
            partition by deal_id
            order by change_time desc
        ) as rn
    from {{ ref('stg_deal_change') }}
    where changed_field_key = 'user_id'
),

deal_status as (
    select
        deal_id,
        new_value,
        row_number() over (
            partition by deal_id
            order by change_time desc
        ) as rn
    from {{ ref('stg_deal_change') }}
    where changed_field_key = 'stage_id'
),

base as (
    select
        deal.deal_id,
        deal.deal_created_at,
        dlr.new_value as latest_lost_reason_id,
        max(case when ds.rn = 1 then ds.new_value end)::int as current_stage_id,
        max(case when dow.rn = 1 then dow.new_value end)::int
            as current_user_id,
        count(distinct ds.new_value) as total_stage,
        count(distinct dow.new_value) - 1 as total_user_change

    from deal
    left outer join deal_lost_reason as dlr
        on
            deal.deal_id = dlr.deal_id
            and dlr.rn = 1

    left outer join deal_owner as dow
        on deal.deal_id = dow.deal_id

    left outer join deal_status as ds
        on deal.deal_id = ds.deal_id
    group by deal.deal_id, deal.deal_created_at, dlr.new_value
)

select
    base.deal_id,
    base.deal_created_at,
    base.latest_lost_reason_id,
    lr.lost_reason as latest_lost_reason,
    base.total_stage,
    base.current_stage_id,
    dm.stage_name as curent_stage_name,
    lf.funnel_step as stage_order,                      -- Update field name to 'current_stage_order'
    base.current_user_id,
    base.total_user_change,
    current_timestamp::timestamp as loaded_at,
    coalesce(base.total_stage < lf.funnel_step, false)  -- Update Does not support Deals with reverse stage change, compare to MAX stage funnel step reached (less than)
        as is_stage_skipped
from base
left outer join {{ ref('dim_stage') }} as dm
    on base.current_stage_id = dm.stage_id

left outer join {{ ref('lookup_funnel') }} as lf
    on base.current_stage_id = lf.stage_id

left outer join {{ ref('dim_lost_reason') }} as lr
    on base.latest_lost_reason_id = lr.lost_reason_id
