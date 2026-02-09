
      
  
    

  create  table "postgres"."public_raw"."raw_activity_types"
  
  
    as
  
  (
    

WITH activity_types AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY id ORDER BY id DESC) AS duplicates_filter -- Source table does not contain an updated_at column;
    FROM "postgres"."public"."activity_types"
)

SELECT *
, MD5('enpal' || activity_types.id) AS "uid"
, CURRENT_TIMESTAMP AS loaded_at
, CAST(null AS timestamp) AS deleted_at
FROM activity_types

WHERE duplicates_filter = 1

  );
  
  