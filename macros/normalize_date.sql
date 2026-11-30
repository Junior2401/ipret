{% macro normalize_date(value_expression) %}
    coalesce(
        try_to_date(trim(cast({{ value_expression }} as varchar)), 'YYYY-MM-DD'),
        try_to_date(trim(cast({{ value_expression }} as varchar)), 'DD/MM/YYYY'),
        try_to_date(trim(cast({{ value_expression }} as varchar)), 'DD-MM-YYYY'),
        try_to_date(trim(cast({{ value_expression }} as varchar)), 'DD.MM.YYYY'),
        try_to_date(trim(cast({{ value_expression }} as varchar)), 'MM/DD/YYYY'),
        try_to_date(trim(cast({{ value_expression }} as varchar)), 'YYYY/MM/DD'),
        try_to_date(trim(cast({{ value_expression }} as varchar)))
    )
{% endmacro %}
