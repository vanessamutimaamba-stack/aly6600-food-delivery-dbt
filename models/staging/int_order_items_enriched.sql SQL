WITH orders_sequenced AS (
    SELECT
        o.*,
        ROW_NUMBER() OVER (
            PARTITION BY o.order_id, o.item_id
            ORDER BY o.order_datetime, o.line_total DESC
        ) AS line_seq,
        SUM(o.line_total) OVER (PARTITION BY o.order_id) AS order_gross_total
    FROM {{ ref('stg_orders') }} o
),

restaurants_scd AS (
    SELECT
        restaurant_id,
        MD5(CAST(restaurant_id AS VARCHAR) || '|' || CAST(dbt_valid_from AS VARCHAR)) AS restaurant_key,
        commission_rate,
        dbt_valid_from AS effective_from,
        dbt_valid_to   AS effective_to
    FROM {{ ref('snap_restaurants') }}
)

SELECT
    MD5(
        CAST(o.order_id AS VARCHAR) || '|' ||
        CAST(o.item_id AS VARCHAR)  || '|' ||
        CAST(o.line_seq AS VARCHAR)
    )                                                           AS order_item_key,
    TO_NUMBER(TO_CHAR(o.order_datetime, 'YYYYMMDD'))            AS order_date_key,
    MD5(CAST(o.customer_id AS VARCHAR))                         AS customer_key,
    COALESCE(r.restaurant_key, MD5(CAST(o.restaurant_id AS VARCHAR))) AS restaurant_key,
    MD5(CAST(o.item_id AS VARCHAR))                             AS item_key,
    MD5(CAST(o.driver_id AS VARCHAR))                           AS driver_key,
    o.order_id,
    o.order_status,
    o.payment_method,
    o.order_datetime,
    o.quantity,
    o.unit_price,
    o.line_total,
    o.discount_amount,
    (o.line_total - o.discount_amount)                          AS net_line_revenue,
    ROUND(
        (o.line_total - o.discount_amount) * COALESCE(r.commission_rate, 0),
        2
    )                                                           AS platform_commission_amount,
    o.order_tip_amount,
    ROUND(
        CASE
            WHEN o.order_gross_total > 0
            THEN o.order_tip_amount * (o.line_total / o.order_gross_total)
            ELSE 0
        END,
        2
    )                                                           AS allocated_tip_amount
FROM orders_sequenced o
LEFT JOIN restaurants_scd r
    ON o.restaurant_id = r.restaurant_id
    AND (
        (o.order_datetime >= r.effective_from AND (o.order_datetime < r.effective_to OR r.effective_to IS NULL))
        OR r.effective_to IS NULL
    )
