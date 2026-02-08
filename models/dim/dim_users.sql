with source as (
    select * from {{ ref('stg_users') }}
)

select
    user_id,
    user_name,
    email,
    modified_at
from source
  
