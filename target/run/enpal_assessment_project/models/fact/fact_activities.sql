
  
    

  create  table "postgres"."public_analytics"."fact_activities__dbt_tmp"
  
  
    as
  
  (
    with source as (
    select * from "postgres"."public_staging"."stg_activity"
)

select
    a.activity_id,
    a.deal_id,
    a.due_to as due_date,
    case when a.done = true then 'Y' else 'N' end as isdone_flag,
    a.type as activity_type,
    a.assigned_to_user as user_id
from source a
  );
  