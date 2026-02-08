
  
    

  create  table "postgres"."public_staging"."stg_activity__dbt_tmp"
  
  
    as
  
  (
    with source as (
    select * 
    from "postgres"."public"."activity"
)

select
    activity_id,
    type,
    assigned_to_user,
    deal_id,
    done,
    due_to::timestamp as due_to
from source
  );
  