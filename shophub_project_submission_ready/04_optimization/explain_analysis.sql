-- 04_optimization/explain_analysis.sql

-- Before optimization
EXPLAIN
SELECT 
    o.order_id,
    c.customer_unique_id,
    SUM(oi.price + oi.freight_value)
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id, c.customer_unique_id;

-- After adding indexes, run EXPLAIN again to compare
