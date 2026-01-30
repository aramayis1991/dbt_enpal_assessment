
  
    

  create  table "postgres"."public_pipedrive_analytics"."stg_pipedrive__fields__dbt_tmp"
  
  
    as
  
  (
    with source as (
    select * from "postgres"."public"."fields"
),

renamed as (
    select
        id as field_id,
        field_key,
        name as field_name,
        field_value_options -- This contains the JSON mapping for lost reasons
    from source
)

select * from renamed
  );
  