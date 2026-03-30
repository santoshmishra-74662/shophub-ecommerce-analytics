-- 03_queries/part_b_queries.sql

-- Q7: Same customer (proxy) with different locations
SELECT 
    customer_unique_id,
    COUNT(DISTINCT customer_city) AS city_count,
    COUNT(DISTINCT customer_state) AS state_count
FROM customers
GROUP BY customer_unique_id
HAVING city_count > 1 OR state_count > 1;

-- Q8: Orphan records
SELECT oi.*
FROM order_items oi
LEFT JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

SELECT oi.*
FROM order_items oi
LEFT JOIN products p ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;

-- Q9: Customers without orders
SELECT COUNT(*) AS customers_without_orders
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- Q10: Payment mismatch (accurate)
SELECT 
    o.order_id,
    ot.order_total,
    pt.payment_total
FROM orders o
JOIN (
    SELECT order_id, SUM(price + freight_value) AS order_total
    FROM order_items
    GROUP BY order_id
) ot ON o.order_id = ot.order_id
JOIN (
    SELECT order_id, SUM(payment_value) AS payment_total
    FROM order_payments
    GROUP BY order_id
) pt ON o.order_id = pt.order_id
WHERE ot.order_total <> pt.payment_total;
