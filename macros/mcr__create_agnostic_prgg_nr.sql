{% macro mcr__create_agnostic_prgg_nr(basis, edicode, edicode2) %}

    case
        when {{ edicode }} is null       and {{ edicode2 }} is null       then {{ basis }}
        when {{ edicode }} is not null   and {{ edicode2 }} is null       then concat({{ basis }}, '__', {{ edicode }})
        when {{ edicode }} is not null   and {{ edicode2 }} is not null   then concat({{ basis }},'__', {{ edicode }}, '__', {{ edicode2 }})
    end as prgg__market_identifier

{% endmacro %}
