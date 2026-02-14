
  
    

  create  table "postgres"."public_pipedrive_mart"."dim_stage__dbt_tmp"
  
  
    as
  
  (
    

select
    stage_id,
    stage_name,
    current_timestamp::timestamp as loaded_at                                       
from "postgres"."public_pipedrive_staging"."stg_stage"
  );
  