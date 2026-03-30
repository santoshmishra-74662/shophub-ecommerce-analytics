-- 03_queries/part_c_aggregations.sql

-- Q11: Monthly revenue + MoM
WITH monthly_revenue AS (
    SELECT 
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
        SUM(op.payment_value) AS revenue
    FROM orders o
    JOIN order_payments op ON o.order_id = op.order_id
    GROUP BY month
)
SELECT 
    month,
    revenue,
    LAG(revenue) OVER (ORDER BY month) AS previous_month_revenue,
    ROUND(
        ((revenue - LAG(revenue) OVER (ORDER BY month)) 
        / LAG(revenue) OVER (ORDER BY month)) * 100, 2
    ) AS mom_growth_percentage
FROM monthly_revenue;

-- Q12: Top 10 products per category
WITH product_revenue AS (
    SELECT 
        p.product_category_name,
        oi.product_id,
        SUM(oi.price + oi.freight_value) AS total_revenue
    FROM order_items oi
    JOIN products p ON oi.product_id = p.product_id
    GROUP BY p.product_category_name, oi.product_id
)
SELECT *
FROM (
    SELECT 
        product_category_name,
        product_id,
        total_revenue,
        DENSE_RANK() OVER (
            PARTITION BY product_category_name 
            ORDER BY total_revenue DESC
        ) AS rnk
    FROM product_revenue
) t
WHERE rnk <= 10;

-- Q13: CLV
SELECT 
    c.customer_unique_id,
    SUM(op.payment_value) AS total_spent,
    CASE 
        WHEN SUM(op.payment_value) >= 10000 THEN 'Gold'
        WHEN SUM(op.payment_value) >= 5000 THEN 'Silver'
        ELSE 'Bronze'
    END AS customer_category
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_payments op ON o.order_id = op.order_id
GROUP BY c.customer_unique_id;

-- Q14: ROLLUP
SELECT 
    YEAR(o.order_purchase_timestamp) AS year,
    MONTH(o.order_purchase_timestamp) AS month,
    DAY(o.order_purchase_timestamp) AS day,
    SUM(op.payment_value) AS total_sales
FROM orders o
JOIN order_payments op ON o.order_id = op.order_id
GROUP BY YEAR(o.order_purchase_timestamp),
         MONTH(o.order_purchase_timestamp),
         DAY(o.order_purchase_timestamp)
WITH ROLLUP;

-- Q15: Seasonal (top category per month)
WITH category_sales AS (
    SELECT 
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
        p.product_category_name,
        SUM(oi.price + oi.freight_value) AS total_revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    GROUP BY month, p.product_category_name
)
SELECT *
FROM (
    SELECT 
        month,
        product_category_name,
        total_revenue,
        DENSE_RANK() OVER (
            PARTITION BY month 
            ORDER BY total_revenue DESC
        ) AS rnk
    FROM category_sales
) t
WHERE rnk = 1;
