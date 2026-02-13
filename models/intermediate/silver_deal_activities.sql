{{
    config(
        materialized='incremental',
        unique_key=['activity_id', 'deal_id', 'due_at'],
        incremental_strategy='merge'
    )
}}

-- Incremental model for deal-linked activities enriched with type attributes.

with activities as (

    select * from {{ ref('bronze_activities') }}

    {% if is_incremental() %}
        -- Reprocess a configurable lookback window for late-arriving updates.
        where due_at >= (
            select
                coalesce(
                    max(due_at) - interval '{{ var("incremental_lookback_days", 30) }} day',
                    '1900-01-01'::timestamp
                )
            from {{ this }}
        )
    {% endif %}

),

activity_types as (

    select * from {{ ref('bronze_activity_types') }}

),

joined as (

    -- Attach activity type metadata to each activity event.
    select
        a.activity_id,
        a.deal_id,
        a.activity_type_key,
        at.activity_type_name,
        a.assigned_to_user_id,
        a.is_done,
        a.due_at
    from activities a
    inner join activity_types at
        on a.activity_type_key = at.type_key

)

select * from joined
