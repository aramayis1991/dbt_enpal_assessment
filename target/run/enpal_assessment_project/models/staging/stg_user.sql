
  create view "postgres"."public_pipedrive_staging"."stg_user__dbt_tmp"
    
    
  as (
    

select
    id::int as user_id,
    trim(lower(name)) as user_name,
    lower(trim(email)) as email,
    modified::timestamp as modified_at,
    row_number() over (partition by id order by modified desc) as user_id_rn
from "postgres"."public"."users"
  );