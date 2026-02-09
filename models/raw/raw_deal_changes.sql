{{
    config(
        materialized = 'incremental',
        unique_key = 'deal_id',
        merge_exclude_columns = ['deleted_at', 'loaded_at', 'duplicates_filter'],
        post_hook = "{{ mark_deleted_records('postgres_public', 'deal_changes', 'deal_id') }}"
    )
}}

WITH deal_changes AS (
    SELECT
        *
    FROM {{ source('postgres_public', 'deal_changes') }}
)

SELECT *
, MD5('enpal' || deal_changes.deal_id) AS "uid"
, CURRENT_TIMESTAMP AS loaded_at
, CAST(null AS timestamp) AS deleted_at
FROM deal_changes
{% if is_incremental() %}
WHERE change_time >= (SELECT COALESCE(MAX(changed_at), '1900-01-01') FROM {{ this }})
{% endif %}