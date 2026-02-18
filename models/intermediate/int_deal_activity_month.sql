with activities as (
    select
        deal_id,
        activity_type_code,
        date_trunc('month', due_to)::date as month
    from {{ ref('stg_pipedrive__activity_dedup') }}
    where due_to is not null
),

pivoted as (
    select
        deal_id,
        month
        {% set cols = activity_type_bool_pivot_cols(ref('stg_pipedrive__activity_dedup')) %}
        {% if cols | length > 0 %},{% endif %}
        {{ cols }}
    from activities
    group by 1, 2
)
select * from pivoted