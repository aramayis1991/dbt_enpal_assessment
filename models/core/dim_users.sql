{{ config(materialized='table') }}

select
    user_id,
    user_name,
    user_email,
    modified_at
from {{ ref('stg_users') }}