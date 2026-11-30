{% macro generate_surrogate_key(field_names) %}
    md5(
        concat_ws(
            '||',
            {% for field_name in field_names %}
                coalesce(cast({{ field_name }} as varchar), '_dbt_utils_surrogate_key_null_')
                {% if not loop.last %},{% endif %}
            {% endfor %}
        )
    )
{% endmacro %}
