
    
    

select
    lost_reasonid as unique_field,
    count(*) as n_records

from "postgres"."public_pipedrive_staging"."stg_lost_reason"
where lost_reasonid is not null
group by lost_reasonid
having count(*) > 1


