-- 03_queries/part_f_window.sql

-- Q25: 7-day moving avg
WITH daily_orders AS (
    SELECT 
        DATE(order_purchase_timestamp) AS order_date,
        COUNT(order_id) AS daily_order_count
    FROM orders
    GROUP BY DATE(order_purchase_timestamp)
)
SELECT 
    order_date,
    daily_order_count,
    AVG(daily_order_count) OVER (
        ORDER BY order_date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS moving_avg_7_days
FROM daily_orders;

-- Q26: LAG gaps
SELECT 
    c.customer_unique_id,
    o.order_id,
    DATE(o.order_purchase_timestamp) AS order_date,
    LAG(DATE(o.order_purchase_timestamp)) OVER (
        PARTITION BY c.customer_unique_id
        ORDER BY o.order_purchase_timestamp
    ) AS previous_order_date,
    DATEDIFF(
        DATE(o.order_purchase_timestamp),
        LAG(DATE(o.order_purchase_timestamp)) OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp
        )
    ) AS days_between_orders
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id;

-- Q27: Top 3 sellers per state
WITH seller_revenue AS (
    SELECT 
        s.seller_id,
        s.seller_state,
        SUM(oi.price + oi.freight_value) AS total_revenue
    FROM order_items oi
    JOIN sellers s ON oi.seller_id = s.seller_id
    GROUP BY s.seller_id, s.seller_state
)
SELECT *
FROM (
    SELECT 
        seller_id,
        seller_state,
        total_revenue,
        RANK() OVER (
            PARTITION BY seller_state
            ORDER BY total_revenue DESC
        ) AS rnk
    FROM seller_revenue
) t
WHERE rnk <= 3;

-- Q28: Running total + %
WITH daily_revenue AS (
    SELECT 
        DATE(o.order_purchase_timestamp) AS order_date,
        SUM(op.payment_value) AS daily_revenue
    FROM orders o
    JOIN order_payments op ON o.order_id = op.order_id
    GROUP BY DATE(o.order_purchase_timestamp)
)
SELECT 
    order_date,
    daily_revenue,
    SUM(daily_revenue) OVER (ORDER BY order_date) AS running_total,
    ROUND((daily_revenue / SUM(daily_revenue) OVER ()) * 100, 2) AS percentage_of_total
FROM daily_revenue;
