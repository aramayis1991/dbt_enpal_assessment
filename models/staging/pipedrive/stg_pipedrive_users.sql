with src as (
  select * from {{ source('postgres_public','users') }}
)
select
  id::int               as user_id,
  name::text            as user_name,
  email::text           as user_email,
  modified::timestamp   as modified_at
from src
