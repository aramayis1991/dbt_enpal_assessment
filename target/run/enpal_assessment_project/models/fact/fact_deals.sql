
  
    

  create  table "postgres"."public_analytics"."fact_deals__dbt_tmp"
  
  
    as
  
  (
    with source as (
    select * from "postgres"."public_staging"."stg_deal_changes"
)

select
    s.deal_id,
    s.change_time,
    s.changed_field_key,
    s.new_value,

    -- foreign keys
    case
        when s.changed_field_key = 'user_id'
        then s.new_value::int
    end as user_id,

    case
        when s.changed_field_key = 'stage_id'
        then s.new_value::int
    end as stage_id,

    case
        when s.changed_field_key = 'lost_reason'
        then s.new_value::int
    end as lost_reason_id,

    -- add_time as timestamp
    case
        when s.changed_field_key = 'add_time'
        then s.new_value::timestamp
    end as add_time

from source s
  );
  