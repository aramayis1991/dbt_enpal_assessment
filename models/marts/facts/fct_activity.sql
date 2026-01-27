{{ config(materialized='table') }}

select
  a.activity_sk,                -- primary key
  a.activity_id,                -- business id (may not be unique)
  a.deal_id,
  a.assigned_to_user_id,
  a.activity_type_key,
  a.is_done,
  a.due_at,
  date_trunc('day', a.due_at)::date as due_date
from {{ ref('stg_pipedrive_activity') }} a