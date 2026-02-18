with src as (
    select
        id as activity_type_id,
        name as activity_type_name,
        active,
        type as activity_type_code
    from {{ source('postgres_public', 'activity_types') }}
)
select * from src
