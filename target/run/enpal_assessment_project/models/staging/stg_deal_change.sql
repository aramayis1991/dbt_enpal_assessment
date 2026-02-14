
  create view "postgres"."public_pipedrive_staging"."stg_deal_change__dbt_tmp"
    
    
  as (
    

--Distinct used to remove duplicate records
select
    distinct
    deal_id::int as deal_id,
    change_time::timestamp as change_time,
    changed_field_key as changed_field_key_raw,
    trim(lower(changed_field_key)) as changed_field_key,    
    new_value
from "postgres"."public"."deal_changes"
  );