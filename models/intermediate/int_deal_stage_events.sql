-- ==========================================================================
-- int_deal_stage_events
--
-- "A deal moved to a new funnel stage."
--
-- One row per stage-change event. Reporting reads this to count how
-- many deals reached each stage in each month.
--
-- WHY THE FILTER IS HERE (not in staging):
--   stg_deal_changes is lossless — all 4 event types pass through.
--   Filtering to stage_id events is a business-scope decision.
--   It belongs here, alongside the cast and the join.
--
-- WHY new_value IS CAST HERE (not in staging):
--   new_value is polymorphic in staging — its meaning depends on
--   changed_field_key. Casting to integer is only valid AFTER we've
--   filtered to stage_id events. This is the earliest safe point.
--
-- FUNNEL_STEP:
--   stage_id cast to text. Reporting UNIONs this with
--   int_sales_call_events which produces sub-steps ('2.1', '3.1').
--   Text sort produces correct funnel order for up to 9 stages:
--     1, 2, 2.1, 3, 3.1, 4, 5, 6, 7, 8, 9
--   Would break at stage 10+ (lexicographic '10' < '2').
--
-- INCREMENTAL:
--   delete+insert on change_time with coalesce fallback.
--   Filters on the raw timestamp — sargable, index-friendly.
-- ==========================================================================

select
    dc.deal_id,
    dc.change_time                          as event_ts,
    date_trunc('month', dc.change_time)     as event_month,
    dc.new_value::integer                   as stage_id,
    s.stage_name                            as kpi_name,
    dc.new_value::text                      as funnel_step

from {{ ref('stg_deal_changes') }} dc
inner join {{ ref('stg_stages') }} s
    on dc.new_value::integer = s.stage_id

where dc.changed_field_key = 'stage_id'

{% if is_incremental() %}
  and {{ get_incremental_timestamp_filter('dc.change_time', 2) }}
{% endif %}