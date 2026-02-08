
  
    

  create  table "postgres"."public_staging"."stg_activity_types__dbt_tmp"
  
  
    as
  
  (
    with source as (
    select * 
    from "postgres"."public"."activity_types"
)

select
    id,
    name as activity_type_name,
    active,
    type as activity_type
from source
  );
  