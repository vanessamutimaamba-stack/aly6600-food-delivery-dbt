SELECT
    CAST(restaurant_id AS INTEGER)          AS restaurant_id,
    TRIM(restaurant_name)                   AS restaurant_name,
    INITCAP(TRIM(cuisine))                  AS cuisine,
    INITCAP(TRIM(city))                     AS city,
    UPPER(TRIM(state))                      AS state,
    CAST(zip AS VARCHAR)                    AS zip,
    CAST(commission_rate AS DECIMAL(5, 4))  AS commission_rate,
    CAST(is_active AS BOOLEAN)              AS is_active
FROM {{ source('raw_food_delivery', 'restaurants') }}
