SELECT
    CAST(customer_id AS INTEGER)            AS customer_id,
    INITCAP(TRIM(first_name))               AS first_name,
    INITCAP(TRIM(last_name))                AS last_name,
    LOWER(TRIM(email))                      AS email,
    TRIM(phone)                             AS phone,
    INITCAP(TRIM(city))                     AS city,
    UPPER(TRIM(state))                      AS state,
    CAST(zip AS VARCHAR)                    AS zip,
    INITCAP(TRIM(loyalty_tier))             AS loyalty_tier,
    CAST(signup_date AS DATE)               AS signup_date
FROM {{ source('raw_food_delivery', 'customers') }}
