
      
  
    

  create  table "postgres"."public_raw"."raw_users"
  
  
    as
  
  (
    

WITH users AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY id ORDER BY modified DESC) AS duplicates_filter  -- Source table does not contain an updated_at column;
    FROM "postgres"."public"."users"
)

SELECT *
, MD5('enpal' || users.id) AS "uid"
, CURRENT_TIMESTAMP AS loaded_at
, CAST(null AS timestamp) AS deleted_at
FROM users

WHERE duplicates_filter = 1

  );
  
  