-- 02_data_cleaning/transactions.sql

START TRANSACTION;

INSERT INTO customers 
VALUES ('test123', 'unique_test', 560001, 'Bangalore', 'KA');

SELECT * FROM customers WHERE customer_id = 'test123';

-- Choose one:
-- COMMIT;
-- or
-- ROLLBACK;
