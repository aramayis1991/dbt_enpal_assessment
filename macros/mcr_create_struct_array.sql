{# macros/create_struct_array.sql #}

{% macro mcr_create_struct_array(aggregate_alias) -%}
  {#-
    Aggregates columns into an array of structs (DuckDB) or objects (Snowflake).
    DuckDB requires named arguments for struct_pack (e.g., key := value).
    Snowflake uses object_construct('key', value).

    Args:
        aggregate_alias (str): The desired alias for the resulting aggregated column.
        *varargs: The columns or expressions to include in the struct/object.
                  Its recommended to alias expressions for clear key names
                  (e.g., 'expression_c as alias_c').

    Usage:
        select
          grouping_key,
          {{ create_struct_array(
              'my_struct_array',        -- Alias for the final column
              'column_a',
              'column_b',
              'lower(column_c) as c_lower' -- Example with aliased expression
          ) }}
        from my_table
        group by grouping_key

    Returns:
        str: The appropriate SQL aggregation function call for the target database.
  -#}

  {#- Get all arguments passed after the first one (the alias) -#}
  {% set cols = varargs %}

  {#- Ensure at least one column is provided -#}
  {% if not cols %}
    {{ exceptions.raise_compiler_error("Macro create_struct_array requires at least one column argument.") }}
  {% endif %}

  {#- Dispatch to the adapter-specific implementation -#}
  {{ return(adapter.dispatch('mcr_create_struct_array', 'macros')(aggregate_alias, cols)) }}

{%- endmacro %}

{# Default (fallback) implementation - raises an error #}
{% macro default__mcr_create_struct_array(aggregate_alias, cols) -%}
  {% do exceptions.raise_compiler_error(
      "Macro create_struct_array is not implemented for the default adapter (" ~ adapter.type() ~ ")."
      " You need to add an implementation for this adapter."
    )
  %}
{%- endmacro %}


{# DuckDB implementation (Updated) #}
{% macro duckdb__mcr_create_struct_array(aggregate_alias, cols) -%}
  {#- DuckDB uses array_agg(struct_pack(key1 := col1, key2 := col2, ...)) -#}
  array_agg(struct_pack(
    {{ cols | join(',\n  ') }}
  ))
  as {{ aggregate_alias }}
{%- endmacro %}


{# Snowflake implementation #}
{% macro snowflake__mcr_create_struct_array(aggregate_alias, cols) -%}
  {#- Snowflake uses array_agg(object_construct('key1', col1, 'key2', col2, ...)) -#}
  {% set object_construct_pairs = [] %}
  {% for col in cols %}
    {#- Append the key-value pair: 'key_name', column_reference -#}
    {% do object_construct_pairs.append("'" ~ col ~ "', " ~ col) %}
  {% endfor %}

  array_agg(object_construct({{ object_construct_pairs|join(', ') }})) as {{ aggregate_alias }}
{%- endmacro %}
