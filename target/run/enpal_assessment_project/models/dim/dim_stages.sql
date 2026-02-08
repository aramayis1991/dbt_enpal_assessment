
  
    

  create  table "postgres"."public_analytics"."dim_stages__dbt_tmp"
  
  
    as
  
  (
    with source as (
    select * from "postgres"."public_staging"."stg_stages"
)

select
    stage_id,
    stage_name
from source
  );
  