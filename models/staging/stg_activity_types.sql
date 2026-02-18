select
  id::text         as activity_type_id,
  "name"::text     as activity_type_name,
  active::boolean  as is_active,
  "type"::text     as activity_type_key
from {{ source('pipedrive', 'activity_types') }}