with src as (
    select
        activity_id,
        type as activity_type_code,
        assigned_to_user as assigned_user_id,
        deal_id,
        done,
        due_to
    from {{ source('postgres_public', 'activity') }}
)
select * from src