{{
  config(materialized='table')
}}

with params as (
  select
    date '2020-01-01' as start_date,
    date '2035-12-31' as end_date
),

spine as (
  select
    generate_series(p.start_date, p.end_date, interval '1 day')::date as date_day
  from params p
),

final as (
  select
    date_day,

    -- basic grains
    date_trunc('week', date_day)::date    as week_start_date,
    date_trunc('month', date_day)::date   as month_start_date,
    date_trunc('quarter', date_day)::date as quarter_start_date,
    date_trunc('year', date_day)::date    as year_start_date,

    -- numeric parts
    extract(isodow from date_day)::int    as iso_day_of_week,   -- 1=Mon ... 7=Sun
    extract(day from date_day)::int       as day_of_month,
    extract(doy from date_day)::int       as day_of_year,
    extract(week from date_day)::int      as week_of_year,
    extract(month from date_day)::int     as month_of_year,
    extract(quarter from date_day)::int   as quarter_of_year,
    extract(year from date_day)::int      as year,

    -- BI-friendly labels
    to_char(date_day, 'Dy')               as day_name_short,    -- Mon
    to_char(date_day, 'Day')             as day_name,          -- Monday (padded)
    trim(to_char(date_day, 'Day'))       as day_name_clean,    -- Monday (clean)
    to_char(date_day, 'Mon')             as month_name_short,  -- Jan
    trim(to_char(date_day, 'Month'))     as month_name,        -- January
    to_char(date_day, 'YYYY-MM')         as year_month,        -- 2024-07
    to_char(date_day, 'IYYY-IW')         as iso_year_week,     -- 2024-31

    -- flags
    (extract(isodow from date_day) in (6,7)) as is_weekend

  from spine
)

select * from final