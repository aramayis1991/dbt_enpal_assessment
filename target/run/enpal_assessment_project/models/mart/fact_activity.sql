
  
    

  create  table "postgres"."public_pipedrive_mart"."fact_activity__dbt_tmp"
  
  
    as
  
  (
    

select
    a.deal_id,
    a.activity_id,
    aty.activity_type_id,
    a.activity_type,
    aty.activity_name,
    a.assigned_to_user,
    a.due_to::timestamp as due_to,
    MAX(a.is_done::int)::boolean as is_done,
    CURRENT_TIMESTAMP::timestamp as loaded_at
from "postgres"."public_pipedrive_staging"."stg_activity" as a
left join "postgres"."public_pipedrive_staging"."stg_activity_type" as aty
    on a.activity_type = aty.activity_type
group by
    a.deal_id,
    a.activity_id,
    aty.activity_type_id,
    a.activity_type,
    aty.activity_name,
    a.assigned_to_user,
    a.due_to
  );
  