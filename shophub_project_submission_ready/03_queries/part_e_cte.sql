-- 03_queries/part_e_cte.sql

-- Q21: Above avg spend per state
WITH customer_spending AS (
    SELECT 
        c.customer_unique_id,
        c.customer_state,
        SUM(op.payment_value) AS total_spent
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_payments op ON o.order_id = op.order_id
    GROUP BY c.customer_unique_id, c.customer_state
)
SELECT *
FROM customer_spending cs
WHERE total_spent > (
    SELECT AVG(total_spent)
    FROM customer_spending
    WHERE customer_state = cs.customer_state
);

-- Q22: 2nd highest product per category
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
WHERE rnk = 2;

-- Q23: Recursive CTE demo
CREATE TABLE IF NOT EXISTS category_hierarchy (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(50),
    parent_id INT
);

INSERT INTO category_hierarchy VALUES
(1, 'Electronics', NULL),
(2, 'Mobiles', 1),
(3, 'Laptops', 1),
(4, 'Gaming Phones', 2),
(5, 'Ultrabooks', 3);

WITH RECURSIVE category_tree AS (
    SELECT category_id, category_name, parent_id, 1 AS level
    FROM category_hierarchy
    WHERE parent_id IS NULL
    UNION ALL
    SELECT c.category_id, c.category_name, c.parent_id, ct.level + 1
    FROM category_hierarchy c
    JOIN category_tree ct ON c.parent_id = ct.category_id
)
SELECT * FROM category_tree;

-- Q24: 3+ consecutive months
WITH customer_months AS (
    SELECT DISTINCT 
        c.customer_unique_id,
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
),
numbered AS (
    SELECT 
        customer_unique_id,
        month,
        ROW_NUMBER() OVER (
            PARTITION BY customer_unique_id 
            ORDER BY month
        ) AS rn
    FROM customer_months
),
grouped AS (
    SELECT 
        customer_unique_id,
        month,
        DATE_SUB(month, INTERVAL rn MONTH) AS grp
    FROM numbered
)
SELECT customer_unique_id
FROM grouped
GROUP BY customer_unique_id, grp
HAVING COUNT(*) >= 3;
