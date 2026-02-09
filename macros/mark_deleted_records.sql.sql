{% macro mark_deleted_records(source_schema, source_table, pk_column) %}

UPDATE {{ this }} t
SET deleted_at = CURRENT_TIMESTAMP
WHERE deleted_at IS NULL
  AND NOT EXISTS (
      SELECT 1
      FROM {{ source(source_schema, source_table) }} s
      WHERE s.{{ pk_column }} = t.{{ pk_column }}
  );

{% endmacro %}