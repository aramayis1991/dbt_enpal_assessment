
    
    

select
    lost_reason_id as unique_field,
    count(*) as n_records

from "postgres"."public_pipedrive_staging"."stg_lost_reason"
where lost_reason_id is not null
group by lost_reason_id
having count(*) > 1


