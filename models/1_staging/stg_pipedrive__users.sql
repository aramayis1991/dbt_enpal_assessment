{{ config(materialized='view') }}

with source as (
    select * from {{ source('pipedrive_raw', 'users') }}
)

select
    cast(id as int) as user_id,
    name as user_name,
    email as user_email,
    cast(modified as timestamp) as last_modified_at
from source