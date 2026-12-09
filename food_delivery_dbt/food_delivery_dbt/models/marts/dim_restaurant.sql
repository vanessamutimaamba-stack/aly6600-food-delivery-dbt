SELECT
    MD5(CAST(restaurant_id AS VARCHAR) || '|' || CAST(dbt_valid_from AS VARCHAR)) AS restaurant_key,
    restaurant_id,
    restaurant_name,
    cuisine,
    city,
    state,
    zip,
    commission_rate,
    is_active,
    dbt_valid_from                                      AS effective_from,
    dbt_valid_to                                        AS effective_to,
    CASE WHEN dbt_valid_to IS NULL THEN TRUE ELSE FALSE END AS is_current
FROM {{ ref('snap_restaurants') }}
