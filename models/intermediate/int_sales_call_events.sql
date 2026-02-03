-- ==========================================================================
-- int_sales_call_events
--
-- "A sales call happened on a deal."
--
-- One row per sales call event. Reporting reads this to count how
-- many deals had each type of sales call in each month.
--
-- WHY THE FILTER IS HERE (not in staging):
--   stg_activity is lossless — all 4 activity types pass through.
--   Filtering to meeting + sc_2 is a business-scope decision: only
--   these two types map to funnel sub-steps. It belongs here.
--
-- FUNNEL STEP MAPPING — a business rule, not a lookup:
--   Sales calls run parallel to stages, not sequential.
--   The position is defined by the sales process:
--     meeting (Sales Call 1) → parallel to stage 2 → step 2.1
--     sc_2    (Sales Call 2) → parallel to stage 3 → step 3.1
--   This is a CASE statement. The mapping is a business decision —
--   not something a lookup table should encode.
--
-- OUTPUT CONTRACT:
--   Same 5 columns as int_deal_stage_events so reporting can UNION
--   them uniformly: deal_id, event_ts, event_month, funnel_step, kpi_name
--
-- INCREMENTAL:
--   delete+insert on due_to with coalesce fallback.
--   Filters on the raw timestamp — sargable, index-friendly.
-- ==========================================================================

select
    a.deal_id,
    a.activity_id,
    a.due_to                                as event_ts,
    date_trunc('month', a.due_to)           as event_month,
    case
        when a.activity_type = 'meeting' then '2.1'
        when a.activity_type = 'sc_2'    then '3.1'
    end                                     as funnel_step,
    at.name                                 as kpi_name

from {{ ref('stg_activity') }} a
inner join {{ ref('stg_activity_types') }} at
    on a.activity_type = at.type

where a.activity_type in ('meeting', 'sc_2')

{% if is_incremental() %}
  and a.due_to >= (
      select coalesce(max(event_ts), '1970-01-01'::timestamp)
      from {{ this }}
  ) - interval '2 days'
{% endif %}