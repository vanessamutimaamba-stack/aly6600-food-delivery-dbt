SELECT
    MD5(CAST(item_id AS VARCHAR))       AS item_key,
    item_id,
    item_name,
    item_category,
    base_price
FROM {{ ref('stg_menu_items') }}
