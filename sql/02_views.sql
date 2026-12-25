-- One row per delivered order, joining 7 tables.
-- Items, main category and reviews are each reduced to one row per order BEFORE joining,
-- so that revenue is never double counted.
DROP TABLE IF EXISTS delivered_orders;

CREATE TABLE delivered_orders AS
WITH items AS (
    SELECT order_id, COUNT(*) AS item_count, SUM(price) AS product_value, SUM(freight_value) AS freight_value
    FROM order_items GROUP BY order_id
),
main_item AS (
    SELECT i.order_id, i.seller_id,
           COALESCE(t.category_english, p.product_category_name, 'unknown') AS category,
           ROW_NUMBER() OVER (PARTITION BY i.order_id ORDER BY i.price DESC, i.order_item_id) AS rn
    FROM order_items i
    JOIN products p USING (product_id)
    LEFT JOIN category_translation t ON t.product_category_name = p.product_category_name
),
last_review AS (
    SELECT order_id, review_score,
           ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY answered_at DESC, review_id) AS rn
    FROM order_reviews
)
SELECT ROW_NUMBER() OVER (ORDER BY o.purchased_at, o.order_id) AS order_key,
       o.order_id, c.customer_unique_id, c.customer_state,
       m.seller_id, s.seller_state, m.category,
       DATE(o.purchased_at)              AS order_date,
       i.item_count, i.product_value, i.freight_value,
       DATEDIFF(o.delivered_at, o.purchased_at)           AS delivery_days,
       DATEDIFF(o.estimated_delivery_at, o.purchased_at)  AS promised_days,
       DATEDIFF(o.delivered_at, o.estimated_delivery_at)  AS days_vs_promise,
       CASE WHEN DATE(o.delivered_at) > DATE(o.estimated_delivery_at) THEN 1 ELSE 0 END AS is_late,
       r.review_score
FROM orders o
JOIN customers c  USING (customer_id)
JOIN items i      ON i.order_id = o.order_id
JOIN main_item m  ON m.order_id = o.order_id AND m.rn = 1
JOIN sellers s    ON s.seller_id = m.seller_id
LEFT JOIN last_review r ON r.order_id = o.order_id AND r.rn = 1
WHERE o.order_status = 'delivered' AND o.delivered_at IS NOT NULL;

ALTER TABLE delivered_orders ADD PRIMARY KEY (order_key), ADD INDEX (seller_id), ADD INDEX (customer_state);

-- Seller scorecard (sellers with 30+ delivered orders)
CREATE OR REPLACE VIEW vw_seller_scorecard AS
SELECT seller_id, MAX(seller_state) AS seller_state,
       COUNT(*)                     AS orders,
       SUM(product_value)           AS revenue,
       AVG(is_late)                 AS late_rate,
       AVG(review_score)            AS avg_review
FROM delivered_orders
GROUP BY seller_id
HAVING COUNT(*) >= 30;
