{{
    config(
        materialized='view'
    )
}}

select
    id                     as user_id,
    trim(name)             as user_name,
    lower(trim(email))     as email,
    modified::timestamp    as modified_at
from {{ source('pipedrive', 'users') }}
