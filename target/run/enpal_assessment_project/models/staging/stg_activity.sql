
  create view "postgres"."public_pipedrive_staging"."stg_activity__dbt_tmp"
    
    
  as (
    

--Distinct used to remove duplicate records
select
    distinct
    activity_id::int,
    type as activity_type_raw,
    trim(lower(type)) as activity_type,
    assigned_to_user::int,
    deal_id::int,
    done::boolean as is_done,
    due_to::timestamp as due_to
from "postgres"."public"."activity"
  );