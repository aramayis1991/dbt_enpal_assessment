
  
    

  create  table "postgres"."public_pipedrive_analytics"."lookup_funnel_step__dbt_tmp"
  
  
    as
  
  (
    

select 
    funnel_step,
    stage_id,
    activity_type_id
from "postgres"."public"."lookup_funnel_step"
  );
  