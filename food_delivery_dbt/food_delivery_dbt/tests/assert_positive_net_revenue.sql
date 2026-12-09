-- Custom SQL Test: Verifies that no order line item has a negative net_line_revenue
-- or a discount exceeding its gross line_total.
-- Downstream Consequence: Negative net_line_revenue distorts net sales, average order
-- value, and platform commission calculations, producing negative commission payouts.

SELECT
    order_item_key,
    order_id,
    line_total,
    discount_amount,
    net_line_revenue
FROM {{ ref('fct_order_items') }}
WHERE net_line_revenue < 0
   OR line_total <= 0
