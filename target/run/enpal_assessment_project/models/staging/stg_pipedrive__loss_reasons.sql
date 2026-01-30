
  
    

  create  table "postgres"."public_pipedrive_analytics"."stg_pipedrive__loss_reasons__dbt_tmp"
  
  
    as
  
  (
    with source as (
    select * from "postgres"."public"."fields"
),

-- Filter only for the 'lost_reason' field
lost_reason_field as (
    select 
        field_value_options::jsonb as options_array
    from source
    where field_key = 'lost_reason'
),

-- Unnest the JSON array into rows
flattened as (
    select
        jsonb_array_elements(options_array) as option_data
    from lost_reason_field
),

final as (
    select
        -- Extract the ID and Label from inside the JSON objects
        option_data ->> 'id' as lost_reason_id,
        option_data ->> 'label' as lost_reason_label
    from flattened
)

select * from final
  );
  