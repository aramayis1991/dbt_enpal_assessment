
    
    

select
    id as unique_field,
    count(*) as n_records

from "postgres"."public_pipedrive_staging"."stg_lost_reason"
where id is not null
group by id
having count(*) > 1


