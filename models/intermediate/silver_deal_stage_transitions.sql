{{
    config(
        materialized='incremental',
        unique_key=['deal_id', 'stage_id', 'transitioned_at'],
        incremental_strategy='merge'
    )
}}

-- Incremental model for stage transition events at deal-stage-timestamp grain.

with stage_changes as (

    select
        deal_id,
        changed_at          as transitioned_at,
        new_value::int      as stage_id
    from {{ ref('bronze_deal_changes') }}
    where field_key = 'stage_id'

    {% if is_incremental() %}
        -- Reprocess a configurable lookback window for late-arriving updates.
        and changed_at >= (
            select
                coalesce(
                    max(transitioned_at) - interval '{{ var("incremental_lookback_days", 30) }} day',
                    '1900-01-01'::timestamp
                )
            from {{ this }}
        )
    {% endif %}

),

stages as (

    select * from {{ ref('bronze_stages') }}

),

joined as (

    -- Add stage labels for downstream reporting.
    select
        sc.deal_id,
        sc.stage_id,
        s.stage_name,
        sc.transitioned_at
    from stage_changes sc
    inner join stages s
        on sc.stage_id = s.stage_id

)

select * from joined
