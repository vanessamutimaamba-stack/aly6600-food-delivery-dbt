SELECT
    CAST(order_id AS INTEGER)                       AS order_id,
    CAST(order_datetime AS TIMESTAMP_NTZ)           AS order_datetime,
    CAST(customer_id AS INTEGER)                    AS customer_id,
    CAST(restaurant_id AS INTEGER)                  AS restaurant_id,
    CAST(driver_id AS INTEGER)                      AS driver_id,
    CAST(item_id AS INTEGER)                        AS item_id,
    CAST(quantity AS INTEGER)                       AS quantity,
    CAST(unit_price AS DECIMAL(10, 2))              AS unit_price,
    CAST(line_total AS DECIMAL(10, 2))              AS line_total,
    COALESCE(CAST(discount AS DECIMAL(10, 2)), 0)   AS discount_amount,
    COALESCE(CAST(tip AS DECIMAL(10, 2)), 0)        AS order_tip_amount,
    CASE LOWER(TRIM(payment_method))
        WHEN 'card'      THEN 'Card'
        WHEN 'paypal'    THEN 'PayPal'
        WHEN 'apple_pay' THEN 'Apple Pay'
        ELSE 'Other'
    END                                             AS payment_method,
    INITCAP(TRIM(order_status))                     AS order_status
FROM {{ source('raw_food_delivery', 'orders') }}
