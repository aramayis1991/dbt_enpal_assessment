
  
    

  create  table "postgres"."public_publication"."dim_stages__dbt_tmp"
  
  
    as
  
  (
    WITH S AS (SELECT * FROM "postgres"."public_base"."base_stages")

SELECT
    stage_id,
    stage_name,
    CASE stage_id
        WHEN 1 THEN 'Lead Generation'
        WHEN 2 THEN 'Qualified Lead'
        WHEN 3 THEN 'Needs Assessment'
        WHEN 4 THEN 'Proposal/Quote Preparation'
        WHEN 5 THEN 'Negotiation'
        WHEN 6 THEN 'Closing'
        WHEN 7 THEN 'Implementation / Onboarding'
        WHEN 8 THEN 'Follow-up / Customer Success'
        WHEN 9 THEN 'Renewal / Expansion'
        ELSE 'Unknown'
    END AS funnel_step,
    uid,
    now() AS updated_at
FROM S
  );
  