
  
    

  create  table "postgres"."public_pipedrive_analytics"."stg_pipedrive__deal_changes__dbt_tmp"
  
  
    as
  
  (
    with source as (
    select * from "postgres"."public"."deal_changes"
),

renamed as (
    select
        deal_id,
        change_time as changed_at,
        changed_field_key as field_key,
        new_value,
        -- We extract the date part for easier daily reporting later
        cast(change_time as date) as changed_date
    from source
)

select * from renamed
  );
  