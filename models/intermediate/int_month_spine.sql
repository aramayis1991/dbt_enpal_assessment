with all_timestamps as (
    select change_time as ts
    from {{ ref('stg_pipedrive__deal_changes_dedup') }}
    where change_time is not null

    union all

    select due_to as ts
    from {{ ref('stg_pipedrive__activity_dedup') }}
    where due_to is not null
),
bounds as (
    select
        date_trunc('month', min(ts))::date as min_month,
        date_trunc('month', max(ts))::date as max_month
    from all_timestamps
),
spine as (
    select
        generate_series(min_month, max_month, interval '1 month')::date as month
    from bounds
)
select *
from spine