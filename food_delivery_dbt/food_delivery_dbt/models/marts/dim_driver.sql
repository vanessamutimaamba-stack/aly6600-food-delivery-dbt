SELECT
    MD5(CAST(driver_id AS VARCHAR))     AS driver_key,
    driver_id,
    driver_name,
    vehicle_type,
    region,
    hire_date,
    status,
    CAST(hire_date AS TIMESTAMP_NTZ)    AS effective_from,
    CAST(NULL AS TIMESTAMP_NTZ)         AS effective_to,
    TRUE                                AS is_current
FROM {{ ref('stg_drivers') }}
