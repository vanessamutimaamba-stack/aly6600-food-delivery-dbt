SELECT
    MD5(CAST(customer_id AS VARCHAR))   AS customer_key,
    customer_id,
    first_name,
    last_name,
    email,
    phone,
    city,
    state,
    zip,
    loyalty_tier,
    signup_date,
    CAST(signup_date AS TIMESTAMP_NTZ)  AS effective_from,
    CAST(NULL AS TIMESTAMP_NTZ)         AS effective_to,
    TRUE                                AS is_current
FROM {{ ref('stg_customers') }}
