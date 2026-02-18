with src as (
    select
        id as user_id,
        name,
        email,
        modified as modified_at
    from {{ source('postgres_public', 'users') }}
)
select * from src
