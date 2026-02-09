
  
    

  create  table "postgres"."public_reporting"."rep_sales_funnel_monthly__dbt_tmp"
  
  
    as
  
  (
    -- Deal stage based funnel steps
SELECT
    DATE_TRUNC('month', f.stage_entered_date) AS month,
    s.stage_id                                AS funnel_step_id,
    s.funnel_step                             AS funnel_step,
    s.stage_name                              AS kpi_name,
    COUNT(DISTINCT f.deal_id)                 AS deals_count
FROM "postgres"."public_publication"."fact_deal_stage_events" f
JOIN "postgres"."public_publication"."dim_stages" s
  ON f.stage_id = s.stage_id
GROUP BY 1, 2, 3, 4

UNION ALL

--Activity based funnel steps (Sales Calls)

SELECT
    DATE_TRUNC('month', f.event_date)         AS month,
    a.funnel_step_order                        AS funnel_step_id,
    a.activity_type_name                             AS funnel_step,
    a.activity_type_name                      AS kpi_name,
    COUNT(DISTINCT f.deal_id)                 AS deals_count
FROM "postgres"."public_publication"."fact_activity_funnel_events" f
JOIN "postgres"."public_publication"."dim_activity_types" a
  ON f.activity_type_id = a.activity_type_id
WHERE a.funnel_step_order IS NOT NULL
GROUP BY 1, 2, 3, 4
  );
  