{# Applying deduplication of provided model by all columns #}

{% macro deduplicate(relation) %}
select distinct *
from {{ relation }}
{% endmacro %}