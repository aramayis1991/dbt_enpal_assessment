
  
    

  create  table "postgres"."public_pipedrive_mart"."fact_deal_owner__dbt_tmp"
  
  
    as
  
  (
    

with user_changes as (

    select
        sdc.deal_id,
        (sdc.new_value)::integer as user_id,
        sdc.change_time
    from "postgres"."public_pipedrive_staging"."stg_deal_change" as sdc
    where sdc.changed_field_key = 'user_id'

),

ordered as (

    select
        deal_id,
        user_id,
        change_time as valid_from,

        lead(change_time) over (
            partition by deal_id
            order by change_time
        ) as next_change_time

    from user_changes

)

select
    md5(deal_id::text || '_' || user_id::text || '_' || valid_from::text)
        as deal_user_id,
    deal_id,
    user_id,
    valid_from,
    next_change_time - interval '1 second' as valid_to,
    row_number() over (
        partition by deal_id
        order by valid_from
    ) as deal_user_order,
    coalesce(next_change_time is null, false) as is_current,    
    current_timestamp as loaded_at

from ordered
  );
  