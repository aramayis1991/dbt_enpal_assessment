
  create view "postgres"."public_staging"."stg_pipedrive__users__dbt_tmp"
    
    
  as (
    

/*
Staging model for users
Sales representatives and system users
*/

with source as (
    select * from "postgres"."public"."users"
),

cleaned as (
    select
        -- Primary identifier
        id as user_id,
        
        -- User details
        name as user_name,
        email as user_email,
        
        -- Temporal fields
        modified::timestamp as last_modified_at,
        date_trunc('day', modified::timestamp) as last_modified_date,
        
        -- Derived fields
        split_part(name, ' ', 1) as first_name,
        split_part(name, ' ', 2) as last_name,
        lower(email) as email_normalized
        
    from source
)

select * from cleaned
  );