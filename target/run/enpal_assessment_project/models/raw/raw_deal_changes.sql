
      
  
    

  create  table "postgres"."public_raw"."raw_deal_changes"
  
  
    as
  
  (
    

WITH deal_changes AS (
    SELECT
        *
    FROM "postgres"."public"."deal_changes"
)

SELECT *
, MD5('enpal' || deal_changes.deal_id) AS "uid"
, CURRENT_TIMESTAMP AS loaded_at
, CAST(null AS timestamp) AS deleted_at
FROM deal_changes

  );
  
  