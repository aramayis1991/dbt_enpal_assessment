
  
    

  create  table "postgres"."public_pipedrive_analytics"."stg_pipedrive__activity_types__dbt_tmp"
  
  
    as
  
  (
    with source as (
    select * from "postgres"."public"."activity_types"
),

renamed as (
    select
        id as activity_type_id,
        name as activity_name,
        type as activity_key -- This matches the 'type' column in the activity table
    from source
)

select * from renamed
  );
  