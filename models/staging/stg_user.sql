{{ config(
    materialized='view',
    schema='pipedrive_staging',
    alias='stg_user'
) }}

select
    id::int as user_id,
    modified::timestamp as modified_at,
    trim(lower(name)) as user_name,
    lower(trim(email)) as email,
    row_number() over (partition by id order by modified desc) as user_id_rn
from {{ source('postgres_public', 'users') }}
