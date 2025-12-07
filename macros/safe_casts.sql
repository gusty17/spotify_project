{% macro safe_date(col) -%}
-- returns SQL expression that safely converts a text column to date or NULL
CASE
  -- Accept yyyy-mm-dd or yyyy/mm/dd
  WHEN {{ col }} IS NULL THEN NULL
  WHEN {{ col }} ~ '^\d{4}[-/]\d{2}[-/]\d{2}$' THEN {{ col }}::date
  ELSE NULL
END
{%- endmacro %}


{% macro safe_numeric(col, min_value=None, max_value=None) -%}

{% if min_value is none and max_value is none %}
  CASE
    WHEN NULLIF(CAST({{ col }} AS TEXT),'') IS NULL THEN NULL
    WHEN NULLIF(CAST({{ col }} AS TEXT),'') ~ '^[+-]?([0-9]*[.])?[0-9]+$' THEN NULLIF(CAST({{ col }} AS TEXT),'')::numeric
    ELSE NULL
  END
{% else %}
  CASE
    WHEN NULLIF(CAST({{ col }} AS TEXT),'') IS NULL THEN NULL
    WHEN NULLIF(CAST({{ col }} AS TEXT),'') ~ '^[+-]?([0-9]*[.])?[0-9]+$' THEN
      CASE
        WHEN (NULLIF(CAST({{ col }} AS TEXT),''))::numeric BETWEEN {{ min_value if min_value is not none else '-999999999' }} AND {{ max_value if max_value is not none else '999999999' }}
        THEN (NULLIF(CAST({{ col }} AS TEXT),''))::numeric
        ELSE NULL
      END
    ELSE NULL
  END
{% endif %}
{%- endmacro %}


{% macro safe_int(col, min_value=None, max_value=None) -%}
{# Same idea but integer - cast to text first to handle numeric source columns #}

CASE
  WHEN NULLIF(CAST({{ col }} AS TEXT),'') IS NULL THEN NULL
  WHEN NULLIF(CAST({{ col }} AS TEXT),'') ~ '^[+-]?[0-9]+$' THEN
    CASE
      WHEN (NULLIF(CAST({{ col }} AS TEXT),''))::bigint BETWEEN {{ min_value if min_value is not none else '-9223372036854775808' }} AND {{ max_value if max_value is not none else '9223372036854775807' }}
      THEN (NULLIF(CAST({{ col }} AS TEXT),''))::integer
      ELSE NULL
    END
  ELSE NULL
END
{%- endmacro %}

{% macro clean_enum(column_name, var_name) %}
{% set valid_values = var(var_name, []) %}

{% if valid_values | length > 0 %}
    CASE
        WHEN {{ column_name }} IN (
            {% for value in valid_values %}
                '{{ value }}'{% if not loop.last %}, {% endif %}
            {% endfor %}
        )
        THEN {{ column_name }}
        ELSE NULL
    END
{% else %}
    NULL
{% endif %}
{% endmacro %}

