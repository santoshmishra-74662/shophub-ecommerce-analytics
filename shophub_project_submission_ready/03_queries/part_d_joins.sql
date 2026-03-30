-- 03_queries/part_d_joins.sql

-- Q16: Customer 360
SELECT 
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    o.order_id,
    o.order_status,
    o.order_purchase_timestamp,
    oi.product_id,
    p.product_category_name,
    oi.price,
    oi.freight_value,
    r.review_score
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
LEFT JOIN order_reviews r ON o.order_id = r.order_id;

-- Q17: Electronics not books
SELECT DISTINCT c.customer_unique_id
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE p.product_category_name = 'electronics'
AND NOT EXISTS (
    SELECT 1
    FROM customers c2
    JOIN orders o2 ON c2.customer_id = o2.customer_id
    JOIN order_items oi2 ON o2.order_id = oi2.order_id
    JOIN products p2 ON oi2.product_id = p2.product_id
    WHERE c2.customer_unique_id = c.customer_unique_id
      AND p2.product_category_name = 'books'
);

-- Q18: Seller best product per category
WITH seller_product_sales AS (
    SELECT 
        oi.seller_id,
        p.product_category_name,
        oi.product_id,
        SUM(oi.price + oi.freight_value) AS total_revenue
    FROM order_items oi
    JOIN products p ON oi.product_id = p.product_id
    GROUP BY oi.seller_id, p.product_category_name, oi.product_id
)
SELECT *
FROM (
    SELECT 
        seller_id,
        product_category_name,
        product_id,
        total_revenue,
        DENSE_RANK() OVER (
            PARTITION BY seller_id, product_category_name
            ORDER BY total_revenue DESC
        ) AS rnk
    FROM seller_product_sales
) t
WHERE rnk = 1;

-- Q19: Market basket
SELECT 
    oi1.product_id AS product_1,
    oi2.product_id AS product_2,
    COUNT(*) AS frequency
FROM order_items oi1
JOIN order_items oi2 
    ON oi1.order_id = oi2.order_id
    AND oi1.product_id < oi2.product_id
GROUP BY oi1.product_id, oi2.product_id
ORDER BY frequency DESC
LIMIT 20;

-- Q20: Shipping delays
SELECT 
    o.order_id,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    s.seller_id,
    s.seller_city,
    s.seller_state,
    o.order_estimated_delivery_date,
    o.order_delivered_customer_date,
    DATEDIFF(
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date
    ) AS delay_days
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN sellers s ON oi.seller_id = s.seller_id
WHERE o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
  AND o.order_delivered_customer_date > o.order_estimated_delivery_date;
