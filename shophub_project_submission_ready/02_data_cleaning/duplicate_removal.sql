-- 02_data_cleaning/duplicate_removal.sql

-- Identify duplicates
SELECT *
FROM (
    SELECT customer_id,
           customer_unique_id,
           ROW_NUMBER() OVER (
               PARTITION BY customer_unique_id 
               ORDER BY customer_zip_code_prefix DESC
           ) AS rn
    FROM customers
) t
WHERE rn > 1;

-- Remove duplicates (keep rn = 1)
DELETE FROM customers
WHERE customer_id NOT IN (
    SELECT customer_id FROM (
        SELECT customer_id,
               ROW_NUMBER() OVER (
                   PARTITION BY customer_unique_id 
                   ORDER BY customer_zip_code_prefix DESC
               ) AS rn
        FROM customers
    ) t
    WHERE rn = 1
);
