
    
    

select
    activity_type_id as unique_field,
    count(*) as n_records

from "postgres"."public_pipedrive_analytics"."stg_pipedrive__activty_types"
where activity_type_id is not null
group by activity_type_id
having count(*) > 1


