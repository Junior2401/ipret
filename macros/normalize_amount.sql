{% macro normalize_amount(value_expression) %}
    case
        when nullif(trim(cast({{ value_expression }} as varchar)), '') is null then null
        else
            round(
                {{ normalize_number(value_expression) }},
                2
            )
    end
{% endmacro %}
