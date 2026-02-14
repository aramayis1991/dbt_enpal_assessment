{{ config(
    materialized='view',
    schema='pipedrive_staging',
    alias='stg_activity'
) }}

--Distinct used to remove duplicate records
select distinct
    activity_id::int,
    type as activity_type_raw,
    assigned_to_user::int,
    deal_id::int,
    done::boolean as is_done,
    due_to::timestamp as due_to,
    trim(lower(type)) as activity_type
from {{ source('postgres_public', 'activity') }}
