
  create view "postgres"."public_pipedrive_staging"."stg_activity_type__dbt_tmp"
    
    
  as (
    

select
    id::int as activity_type_id,
    trim(name) as activity_name_raw,
    trim(initcap(name)) as activity_name,
    case 
        when lower(active) = 'yes' then true 
        when lower(active) = 'no' then false         
        else null 
    end as is_active,
    trim(type) as activity_type_raw,
    trim(lower(type)) as activity_type
from "postgres"."public"."activity_types"
  );