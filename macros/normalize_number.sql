{% macro normalize_number(value_expression) %}
    try_to_decimal(
        replace(
            replace(
                replace(
                    replace(
                        replace(
                            trim(cast({{ value_expression }} as varchar)),
                            chr(160),
                            ''
                        ),
                        chr(128),
                        ''
                    ),
                    ' ',
                    ''
                ),
                '€',
                ''
            ),
            ',',
            '.'
        ),
        38,
        10
    )
{% endmacro %}
