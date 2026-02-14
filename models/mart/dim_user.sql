{{ config(
    materialized = 'table',
    schema = 'pipedrive_mart',
    alias = 'dim_user',
    unique_key = 'user_id'
) }}

with base as (
    select
        *,
        trim(regexp_replace(user_name, '^.*?\.\s+', '', 'i')) as user_name_clean
    from {{ ref('stg_user') }}
)

select
    user_id,
    user_name as full_user_name,
    user_name_clean as user_name,
    email,
    modified_at,
    current_timestamp::timestamp as loaded_at,
    initcap(split_part(user_name_clean, ' ', 1)) as user_first_name,
    initcap(split_part(user_name_clean, ' ', 2)) as user_last_name,
    upper(split_part(user_name_clean, ' ', 3)) as user_suffix
from base
where user_id_rn = 1
