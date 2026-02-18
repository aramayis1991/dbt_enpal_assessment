with src as (
    select
        stage_id,
        stage_name
    from {{ source('postgres_public', 'stages') }}
)
select * from src