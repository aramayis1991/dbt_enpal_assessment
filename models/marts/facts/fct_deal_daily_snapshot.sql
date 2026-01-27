{{
  config(
    materialized='incremental',
    incremental_strategy='delete+insert',
    unique_key=['date_day','deal_id']
  )
}}

{% set backfill_days = 90 %}

with dates as (

  select date_day
  from {{ ref('dim_date') }}

  {% if is_incremental() %}
    where date_day >= (current_date - interval '{{ backfill_days }} day')::date
  {% endif %}

),

stage_hist as (
  select
    deal_id,
    stage_id,
    valid_from::date as valid_from_date,
    coalesce(valid_to::date, date '2999-12-31') as valid_to_date
  from {{ ref('int_deal_stage_state_history') }}
),

snap as (
  select
    d.date_day,
    h.deal_id,
    h.stage_id
  from dates d
  join stage_hist h
    on d.date_day >= h.valid_from_date
   and d.date_day <  h.valid_to_date
)

select
  date_day,
  deal_id,
  stage_id
from snap