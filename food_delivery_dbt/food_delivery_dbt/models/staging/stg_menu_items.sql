SELECT
    CAST(item_id AS INTEGER)                AS item_id,
    CAST(restaurant_id AS INTEGER)          AS restaurant_id,
    TRIM(item_name)                         AS item_name,
    INITCAP(TRIM(item_category))            AS item_category,
    CAST(base_price AS DECIMAL(10, 2))      AS base_price
FROM {{ source('raw_food_delivery', 'menu_items') }}
