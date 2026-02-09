{{
    config(
        materialized = 'incremental',
        unique_key = 'stage_id',
        merge_exclude_columns = ['deleted_at', 'loaded_at', 'duplicates_filter'],
        post_hook = "{{ mark_deleted_records('postgres_public', 'stages', 'stage_id') }}"
    )
}}

WITH stages AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY stage_id ORDER BY stage_id DESC) AS duplicates_filter   -- Source table does not contain an updated_at column;
    FROM {{ source('postgres_public', 'stages') }}
)

SELECT *
, MD5('enpal' || stages.stage_id) AS "uid"
, CURRENT_TIMESTAMP AS loaded_at
, CAST(null AS timestamp) AS deleted_at
FROM stages
{% if is_incremental() %}
WHERE updated_at >= (SELECT DATE_ADD('day', -15, MAX(updated_at)) FROM {{ this }}) AND stages.duplicates_filter = 1   -- Source table does not contain an updated_at column;
{% else %}
WHERE duplicates_filter = 1
{% endif %}