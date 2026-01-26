with dc as (
  select
    deal_id,
    change_at as event_at,
    changed_field_key,
    new_value
  from {{ ref('stg_pipedrive_deal_changes') }}
  where changed_field_key in ('add_time', 'stage_id', 'user_id', 'lost_reason')
    and new_value is not null
),

typed as (
  select
    deal_id,
    event_at,
    case
      when changed_field_key = 'add_time'     then 'created'
      when changed_field_key = 'stage_id'     then 'stage_changed'
      when changed_field_key = 'user_id'      then 'owner_changed'
      when changed_field_key = 'lost_reason'  then 'lost'
      else 'unknown'
    end as event_type,
    case when changed_field_key = 'add_time' then null else changed_field_key end as field_key,
    case when changed_field_key = 'add_time' then null else new_value::text end as new_value
  from dc
),

created_one as (
  select
    deal_id,
    min(event_at) as event_at
  from typed
  where event_type = 'created'
  group by 1
),

created_event as (
  select
    deal_id,
    event_at,
    'created'::text as event_type,
    null::text as field_key,
    null::text as new_value
  from created_one
),

non_created as (
  select
    deal_id,
    event_at,
    event_type,
    field_key,
    new_value
  from typed
  where event_type <> 'created'
),

unioned as (
  select * from created_event
  union all
  select * from non_created
),

ranked as (
  select
    *,
    row_number() over (
      partition by deal_id, event_at
      order by
        case event_type
          when 'created'       then 1
          when 'stage_changed' then 2
          when 'owner_changed' then 3
          when 'lost'          then 4
          else 9
        end,
        coalesce(field_key, ''),
        coalesce(new_value, '')
    ) as event_rank_in_ts
  from unioned
)

select
  {{ dbt_utils.default__generate_surrogate_key([
    "deal_id::text",
    "event_at::text",
    "event_rank_in_ts::text"
  ]) }} as event_id,

  deal_id,
  event_at,
  event_type,
  field_key,
  new_value,
  event_rank_in_ts
from ranked