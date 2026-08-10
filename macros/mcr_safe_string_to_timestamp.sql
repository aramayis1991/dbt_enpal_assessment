{% macro mcr_safe_string_to_timestamp(string_col) -%}
{#
    Safely parses a string column into a timestamp.

    Handles three cases:
    1. String is a valid timestamp: Parses it directly.
    2. String is a valid date: Parses it as a timestamp at midnight (00:00:00).
    3. String is invalid/unparseable: Returns NULL.

    Args:
        string_col (str): The name of the column containing the string to parse.

    Returns:
        Timestamp (adapter-specific, typically TIMESTAMP or TIMESTAMP_NTZ). NULL on failure.

    Supported Adapters:
        - DuckDB
        - Snowflake
#}
    {{ return(adapter.dispatch('mcr_safe_string_to_timestamp')(string_col)) }}
{%- endmacro %}

{% macro default__mcr_safe_string_to_timestamp(string_col) %}
    {# Raise a compiler error if this macro is called on an unsupported adapter #}
    {{ exceptions.raise_compiler_error("safe_string_to_timestamp is not implemented for adapter " + adapter.type()) }}
{% endmacro %}

{% macro duckdb__mcr_safe_string_to_timestamp(string_col) %}
    coalesce(
        try_strptime({{ string_col }}, '%d.%m.%Y %H:%M:%S'),
        try_strptime({{ string_col }}, '%d.%m.%Y'),
        try_strptime({{ string_col }}, '%Y-%m-%d %H:%M:%S'),
        try_strptime({{ string_col }}, '%Y%m%d%H%MTZH') -- I put the same pattern here as for snowflake. Not sure if it will work.
    )
{% endmacro %}


{% macro snowflake__mcr_safe_string_to_timestamp(string_col) %}
    {#
        Snowflake implementation using TRY_TO_TIMESTAMP and TRY_TO_DATE.
        Requires chaining COALESCE for multiple formats and explicit IFF logic.
        Casts DATE results to TIMESTAMP_NTZ (midnight).
        Returns TIMESTAMP_NTZ by default.
    #}
    --  used by                                                                                        utlv_begin_on_utc
    {% set timestamp_formats = ['DD.MM.YYYY HH24:MI:SS', 'DD.MM.YYYY HH24:MI:SS', 'YYYY-MM-DD HH24:MI:SS', "YYYYMMDDHH24MITZH", 'YYYY-MM-DD HH:MI:SS.FF3'] %}
    {% set date_formats = ['DD.MM.YYYY', 'DD.MM.YYYY', 'YYYY-MM-DD'] %}

    {# Generate COALESCE chain for timestamp formats #}
    {% set try_timestamp_sql %}
        coalesce(
        {% for fmt in timestamp_formats -%}
        try_to_timestamp({{ string_col }}, '{{ fmt }}')
        {%- if not loop.last %}, {% endif -%}
        {% endfor %}
        )
    {% endset %}

    {# Generate COALESCE chain for date formats #}
    {% set try_date_sql %}
        coalesce(
        {% for fmt in date_formats -%}
        try_to_date({{ string_col }}, '{{ fmt }}')
        {%- if not loop.last %}, {% endif -%}
        {% endfor %}
        )
    {% endset %}

    {# Apply conditional logic using IFF #}
    iff(
        ({{ try_timestamp_sql }}) is not null,
        ({{ try_timestamp_sql }})::timestamp_ntz, -- Return timestamp if valid
        iff(
            ({{ try_date_sql }}) is not null,
            ({{ try_date_sql }})::timestamp_ntz, -- Return date cast to timestamp (midnight) if valid
            null::timestamp_ntz -- Return NULL if both fail, cast NULL for type consistency
        )
    )
{% endmacro %}



{% macro mcr_correct_utc(utc_timestamp) -%}
{#
    Removes the time (!!) of day from utc timestamps and adds 1 day to the date.
    We assume that the result is correct because wilken makes the corresponding mistake in storing the utc timestamp.

    Args:
        utc_timestamp (timestamp_ntz): The name of the column containing the string to parse.

    Returns:
        Timestamp (adapter-specific, date for snowflake). -- TODO: I think upon failure this might not return null but raise an error

    Supported Adapters:
        -- TODO: DuckDB
        - Snowflake
#}
    {{ return(adapter.dispatch('mcr_correct_utc')(utc_timestamp)) }}
{%- endmacro %}

{% macro snowflake__mcr_correct_utc(utc_timestamp) %} -- TODO: DuckDB
    DATEADD(day, 1, CAST({{ utc_timestamp }} AS DATE))    -- If you're not in german timezone, this is the unwanted easter egg you were looking for. Greetings, Yannick
{% endmacro %}

{% macro duckdb__mcr_correct_utc(utc_timestamp) %}
    DATEADD('day', 1, CAST({{ utc_timestamp }} AS DATE))
{% endmacro %}
