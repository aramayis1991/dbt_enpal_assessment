{{ config(
    materialized='view',
    schema='pipedrive_staging',
    alias='stg_activity_type'
) }}

select
    id::int as activity_type_id,
    name as activity_name_raw,
    trim(initcap(name)) as activity_name,
    case
        when lower(active) = 'yes' then true
        when lower(active) = 'no' then false
    end as is_active,
    trim(type) as activity_type_raw,
    trim(lower(type)) as activity_type
from {{ source('postgres_public', 'activity_types') }}
