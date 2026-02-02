
    
    

select
    type as unique_field,
    count(*) as n_records

from "postgres"."public"."activity_types"
where type is not null
group by type
having count(*) > 1


