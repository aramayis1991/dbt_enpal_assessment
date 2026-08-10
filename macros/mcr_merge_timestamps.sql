{% macro mcr_merge_timestamps(time_cols) %}
    /* Merges a primary and a secondary timestamp into one timestamp.
    Uses the primary timestamp when available. Otherwise, uses the secondary timestamp.
    Null if neither available.
    This is really just cast(coalesce([...])) and should thus be removed.*/
    {%- set columns = [] -%}
    {% for col in time_cols %}
        -- assert every col ends with _primary or _secondary
        {% if not (col.endswith('_primary') or col.endswith('_secondary')) %}
            {% do exceptions.raise("Every time-column must be labeled _primary or _secondary. Invalid column: " ~ col) %}
        {% elif col[:-8] + '_secondary' in time_cols %}  -- col is primary and there is a corresponding secondary column
            {%- do columns.append(
                "CASE
                    WHEN " ~ col ~ " is not null then CAST(" ~ col ~ " AS DATE)
                    WHEN " ~ col[:-8] ~ '_secondary' ~ " is not null then CAST(" ~ col[:-8] ~ '_secondary' ~ " AS DATE)
                    ELSE Null
                END AS " ~ col[:-8]
            )-%}
        {% elif col.endswith('_primary') and col[:-8] + '_secondary' not in time_cols %}   -- col is primary and secondary is not available
            {% do columns.append("CAST(" ~ col[:-8] ~ " AS DATE)") %}
        {% elif col.endswith('_secondary') and col[:-10] + '_primary' not in time_cols %}     -- col is secondary and primary is not available
            {% do columns.append("CAST(" ~ col[:-10] ~ " AS DATE)") %}
        {% endif %}
    {% endfor %}
    {{ columns | join(", ")}}
{% endmacro %}
