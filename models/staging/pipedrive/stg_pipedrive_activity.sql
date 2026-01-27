with src as (
  select * from {{ source('postgres_public','activity') }}
)
select
  {{ dbt_utils.default__generate_surrogate_key([
      'activity_id',
      'deal_id'
  ]) }} as activity_sk,
  activity_id::int        as activity_id,
  deal_id::int            as deal_id,
  type::text              as activity_type_key,
  assigned_to_user::int   as assigned_to_user_id,
  done::boolean           as is_done,
  nullif(due_to::text,'')::timestamp as due_at
from src
