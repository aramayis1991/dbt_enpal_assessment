{{
    config(
        materialized = 'incremental',
        unique_key = 'activity_id',
        merge_exclude_columns = ['deleted_at', 'loaded_at', 'duplicates_filter'],
        post_hook = "{{ mark_deleted_records('postgres_public', 'activity', 'activity_id') }}"
    )
}}

WITH activity AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY activity_id ORDER BY due_to DESC) AS duplicates_filter  -- Source table does not contain an updated_at column;
    FROM {{ source('postgres_public', 'activity') }}
)

SELECT *
, MD5('enpal' || activity.activity_id) AS "uid"
, CURRENT_TIMESTAMP AS loaded_at
, CAST(null AS timestamp) AS deleted_at
FROM activity
{% if is_incremental() %}
WHERE updated_at >= (SELECT DATE_ADD('day', -15, MAX(updated_at)) FROM {{ this }}) AND activity.duplicates_filter = 1  -- Source table does not contain an updated_at column;
{% else %}
WHERE duplicates_filter = 1
{% endif %}