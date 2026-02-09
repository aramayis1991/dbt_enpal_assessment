
      
  
    

  create  table "postgres"."public_raw"."raw_fields"
  
  
    as
  
  (
    

WITH fields AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY id ORDER BY id DESC) AS duplicates_filter  -- Source table does not contain an updated_at column;
    FROM "postgres"."public"."fields"
)

SELECT *
, MD5('enpal' || fields.id) AS "uid"
, CURRENT_TIMESTAMP AS loaded_at
, CAST(null AS timestamp) AS deleted_at
FROM fields

WHERE duplicates_filter = 1

  );
  
  