with base as (
    select
        field_id,
        field_key,
        field_name,
        field_value_options
    from {{ ref('stg_pipedrive__fields') }}
--    where field_value_options is not null
),

flattened as (
    select
        b.field_id,
        b.field_key,
        b.field_name,
        (opt ->> 'id')::int    as option_id,
        opt ->> 'label'       as option_label
    from base b
    left join lateral (
        select opt
        from jsonb_array_elements(coalesce(b.field_value_options, '[]'::jsonb)) as opt
    ) opt on true
)

select * from flattened
