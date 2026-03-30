-- 02_data_cleaning/data_quality_checks.sql

-- 1. Missing approval date
SELECT COUNT(*) AS missing_approval
FROM orders
WHERE order_approved_at IS NULL;

-- 2. Missing product category
SELECT COUNT(*) AS missing_category
FROM products
WHERE product_category_name IS NULL;

-- 3. Duplicate geolocations
SELECT geolocation_zip_code_prefix, COUNT(*) AS cnt
FROM geolocation
GROUP BY geolocation_zip_code_prefix
HAVING COUNT(*) > 1;

-- 4. Duplicate customers
SELECT customer_unique_id, COUNT(*) AS cnt
FROM customers
GROUP BY customer_unique_id
HAVING COUNT(*) > 1;

-- 5. Orphan orders (no customer)
SELECT o.order_id
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- 6. Orphan order_items -> products
SELECT oi.order_id, oi.product_id
FROM order_items oi
LEFT JOIN products p ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;

-- 7. Payment mismatch
SELECT o.order_id,
       SUM(oi.price + oi.freight_value) AS order_total,
       SUM(op.payment_value) AS payment_total
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN order_payments op ON o.order_id = op.order_id
GROUP BY o.order_id
HAVING order_total <> payment_total;

-- 8. Invalid review score
SELECT *
FROM order_reviews
WHERE review_score NOT BETWEEN 1 AND 5;

-- 9. Missing review comments
SELECT COUNT(*) AS missing_reviews
FROM order_reviews
WHERE review_comment_message IS NULL;

-- 10. Distinct states
SELECT DISTINCT customer_state FROM customers;
