with history as (
    select * from {{ ref('int_pipedrive__stage_history') }}
),

mapping as (
    select * from {{ ref('int_pipedrive__funnel_steps') }}
),

history_with_steps as (
    select
        deal_id,
        cast(funnel_month as date) as month,
        -- Aligning history IDs to the numeric funnel_step keys in our mapping table
        case 
            when stage_id = 1021 then 2.1
            when stage_id = 1031 then 3.1
            else cast(stage_id as numeric)
        end as funnel_step
    from history
)

select
    h.month,
    m.kpi_name,
    h.funnel_step,
    count(distinct h.deal_id) as deals_count
from history_with_steps h
-- Joining to pull the names (kpi_name) dynamically
left join mapping m 
    on h.funnel_step = m.funnel_step
group by 1, 2, 3
order by month asc, funnel_step asc