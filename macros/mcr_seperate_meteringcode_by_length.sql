{% macro mcr_seperate_meteringcode_by_length(column, mc_case, include_int_casting = 'true') %}


{% if mc_case == 'mc_33' %}
    case
        when len(trim({{column}})) = 33 then trim({{column}})
        else null
    end as meteringcode_len_33

{% elif mc_case == 'mc_11' and include_int_casting == 'true' %}
    case
        when len(trim({{column}})) = 11 then try_cast(trim({{column}}) as bigint)
        else null
    end as meteringcode_len_11

{% elif mc_case == 'mc_11' and include_int_casting == 'false' %}
    case
        when len(trim({{column}})) = 11 then trim({{column}})
        else null
    end as meteringcode_len_11


{% endif %}


{% endmacro %}
