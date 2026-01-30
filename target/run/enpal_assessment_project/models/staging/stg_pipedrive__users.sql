
  
    

  create  table "postgres"."public_pipedrive_analytics"."stg_pipedrive__users__dbt_tmp"
  
  
    as
  
  (
    with source as (
    select * from "postgres"."public"."users"
),

renamed as (
    select
        id as user_id,
        name as user_name,
        email as user_email
    from source
)

select * from renamed
  );
  