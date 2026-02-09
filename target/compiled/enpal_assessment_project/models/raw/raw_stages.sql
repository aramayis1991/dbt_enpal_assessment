

WITH stages AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY stage_id ORDER BY stage_id DESC) AS duplicates_filter   -- Source table does not contain an updated_at column;
    FROM "postgres"."public"."stages"
)

SELECT *
, MD5('enpal' || stages.stage_id) AS "uid"
, CURRENT_TIMESTAMP AS loaded_at
, CAST(null AS timestamp) AS deleted_at
FROM stages

WHERE duplicates_filter = 1
