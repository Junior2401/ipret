{% macro normalize_integer(value_expression) %}
    try_to_number(
        replace(
            replace(
                trim(cast({{ value_expression }} as varchar)),
                ' ',
                ''
            ),
            ',',
            '.'
        ),
        38,
        0
    )
{% endmacro %}
