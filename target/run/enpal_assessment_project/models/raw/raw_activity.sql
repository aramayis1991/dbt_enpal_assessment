
      
  
    

  create  table "postgres"."public_raw"."raw_activity"
  
  
    as
  
  (
    

WITH activity AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY activity_id ORDER BY due_to DESC) AS duplicates_filter  -- Source table does not contain an updated_at column;
    FROM "postgres"."public"."activity"
)

SELECT *
, MD5('enpal' || activity.activity_id) AS "uid"
, CURRENT_TIMESTAMP AS loaded_at
, CAST(null AS timestamp) AS deleted_at
FROM activity

WHERE duplicates_filter = 1

  );
  
  