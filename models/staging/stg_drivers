SELECT
    CAST(driver_id AS INTEGER)              AS driver_id,
    INITCAP(TRIM(driver_name))              AS driver_name,
    INITCAP(TRIM(vehicle_type))             AS vehicle_type,
    INITCAP(TRIM(region))                   AS region,
    CAST(hire_date AS DATE)                 AS hire_date,
    INITCAP(TRIM(status))                   AS status
FROM {{ source('raw_food_delivery', 'drivers') }}
