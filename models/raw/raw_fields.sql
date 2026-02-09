{{
    config(
        materialized = 'incremental',
        unique_key = 'id',
        merge_exclude_columns = ['deleted_at', 'loaded_at', 'duplicates_filter'],
        post_hook = "{{ mark_deleted_records('postgres_public', 'fields', 'id') }}"
    )
}}

WITH fields AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY id ORDER BY id DESC) AS duplicates_filter  -- Source table does not contain an updated_at column;
    FROM {{ source('postgres_public', 'fields') }}
)

SELECT *
, MD5('enpal' || fields.id) AS "uid"
, CURRENT_TIMESTAMP AS loaded_at
, CAST(null AS timestamp) AS deleted_at
FROM fields
{% if is_incremental() %}
WHERE updated_at >= (SELECT DATE_ADD('day', -15, MAX(updated_at)) FROM {{ this }}) AND fields.duplicates_filter = 1  -- Source table does not contain an updated_at column;
{% else %}
WHERE duplicates_filter = 1
{% endif %}