
  
    

  create  table "postgres"."public_analytics"."dim_users__dbt_tmp"
  
  
    as
  
  (
    with source as (
    select * from "postgres"."public_staging"."stg_users"
)

select
    user_id,
    user_name,
    email,
    modified_at
from source
  );
  