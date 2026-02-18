with stage_steps as (
    select
        stage_id::numeric(3,1) as funnel_step,
        'Step ' || stage_id::text || ': ' || stage_name as kpi_name,
        'stage' as source_type
    from {{ ref('stg_pipedrive__stages') }}
),

activity_steps as (
    select * from (
        values
            (2.1::numeric(3,1), 'Step 2.1: Sales Call 1'::text, 'activity'::text),
            (3.1::numeric(3,1), 'Step 3.1: Sales Call 2'::text, 'activity'::text)
    ) as v(funnel_step, kpi_name, source_type)
),

final as (
    select * from stage_steps
    union all
    select * from activity_steps
)

select
    funnel_step,
    kpi_name,
    source_type
from final
order by funnel_step
