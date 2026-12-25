-- Q1. Headline numbers for delivered orders
SELECT COUNT(*) AS orders, ROUND(SUM(product_value + freight_value), 0) AS order_value_brl,
       ROUND(AVG(delivery_days), 1) AS avg_delivery_days,
       ROUND(100 * AVG(is_late), 1) AS late_pct,
       ROUND(AVG(review_score), 2)  AS avg_review
FROM delivered_orders;

-- Q2. How much does a late delivery hurt the review score?
SELECT CASE WHEN is_late = 1 THEN 'Late' ELSE 'On time' END AS delivery,
       COUNT(review_score) AS reviewed_orders,
       ROUND(AVG(review_score), 2) AS avg_review,
       ROUND(100 * AVG(review_score <= 2), 1) AS low_review_pct
FROM delivered_orders
GROUP BY delivery;

-- Q3. Does it get worse the longer the delay?
SELECT CASE
           WHEN days_vs_promise <= -8 THEN '1. 8+ days early'
           WHEN days_vs_promise <= 0  THEN '2. 0-7 days early'
           WHEN days_vs_promise <= 3  THEN '3. 1-3 days late'
           WHEN days_vs_promise <= 7  THEN '4. 4-7 days late'
           ELSE '5. 8+ days late'
       END AS delivery_band,
       COUNT(*) AS orders, ROUND(AVG(review_score), 2) AS avg_review
FROM delivered_orders
GROUP BY delivery_band
ORDER BY delivery_band;

-- Q4. Which customer states get the worst service (min. 300 orders)?
SELECT customer_state, COUNT(*) AS orders, ROUND(AVG(delivery_days), 1) AS avg_days,
       ROUND(100 * AVG(is_late), 1) AS late_pct,
       RANK() OVER (ORDER BY AVG(is_late) DESC) AS late_rank
FROM delivered_orders
GROUP BY customer_state
HAVING COUNT(*) >= 300
ORDER BY late_rank
LIMIT 10;

-- Q5. Which sellers are late at least twice as often as average, and how much do they matter?
-- (Compare late_share with order_share: big sellers have many late orders simply because of volume.)
WITH overall AS (
    SELECT AVG(is_late) AS avg_late, SUM(is_late) AS total_late, COUNT(*) AS total_orders
    FROM delivered_orders
)
SELECT COUNT(*) AS problem_sellers,
       ROUND(100 * SUM(s.orders) / MAX(o.total_orders), 1)             AS order_share_pct,
       ROUND(100 * SUM(s.orders * s.late_rate) / MAX(o.total_late), 1) AS late_share_pct
FROM vw_seller_scorecard s
CROSS JOIN overall o
WHERE s.late_rate >= 2 * o.avg_late;

-- Q6. Month-by-month late rate with a 3-month moving average (Jan 2017 - Aug 2018)
WITH monthly AS (
    SELECT DATE_FORMAT(order_date, '%Y-%m') AS month, COUNT(*) AS orders, SUM(is_late) AS late_orders
    FROM delivered_orders
    WHERE order_date BETWEEN '2017-01-01' AND '2018-08-31'
    GROUP BY month
)
SELECT month, orders, ROUND(100 * late_orders / orders, 1) AS late_pct,
       ROUND(100 * SUM(late_orders) OVER w / SUM(orders) OVER w, 1) AS late_pct_3m
FROM monthly
WINDOW w AS (ORDER BY month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)
ORDER BY month;

-- Q7. Do orders shipped within one state arrive more reliably?
SELECT CASE WHEN customer_state = seller_state THEN 'Same state' ELSE 'Different state' END AS route,
       COUNT(*) AS orders, ROUND(AVG(delivery_days), 1) AS avg_days, ROUND(100 * AVG(is_late), 1) AS late_pct
FROM delivered_orders
GROUP BY route;
