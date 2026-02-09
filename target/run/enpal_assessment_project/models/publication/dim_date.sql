
  
    

  create  table "postgres"."public_publication"."dim_date__dbt_tmp"
  
  
    as
  
  (
    SELECT
    date_day                                   AS date_key,      -- YYYY-MM-DD
    EXTRACT(YEAR  FROM date_day)               AS year,
    EXTRACT(QUARTER FROM date_day)             AS quarter,
    EXTRACT(MONTH FROM date_day)               AS month,
    TO_CHAR(date_day, 'Month')                 AS month_name,
    EXTRACT(WEEK FROM date_day)                AS week,
    EXTRACT(DAY FROM date_day)                 AS day,
    EXTRACT(DOW FROM date_day)                 AS day_of_week,
    TO_CHAR(date_day, 'Day')                   AS day_name,
    CASE WHEN EXTRACT(DOW FROM date_day) IN (0,6)
         THEN true ELSE false END              AS is_weekend
FROM (
    SELECT generate_series(
        DATE '2015-01-01',
        DATE '2035-12-31',
        INTERVAL '1 day'
    )::date AS date_day
) d
  );
  