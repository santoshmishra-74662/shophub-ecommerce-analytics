-- 04_optimization/stored_procedure.sql

DELIMITER //

CREATE PROCEDURE calculate_discount(IN input_order_id VARCHAR(50))
BEGIN
    DECLARE cust_id VARCHAR(50);
    DECLARE order_value DECIMAL(10,2);
    DECLARE order_count INT;
    DECLARE discount DECIMAL(10,2);

    SELECT customer_id INTO cust_id
    FROM orders
    WHERE order_id = input_order_id;

    SELECT SUM(price + freight_value) INTO order_value
    FROM order_items
    WHERE order_id = input_order_id;

    SELECT COUNT(*) INTO order_count
    FROM orders
    WHERE customer_id = cust_id;

    IF order_count = 1 THEN
        SET discount = order_value * 0.15;
    ELSEIF order_value > 500 THEN
        SET discount = order_value * 0.10;
    ELSEIF order_count >= 5 THEN
        SET discount = order_value * 0.05;
    ELSE
        SET discount = 0;
    END IF;

    SELECT 
        input_order_id AS order_id,
        cust_id AS customer_id,
        order_value,
        order_count,
        discount AS discount_amount,
        (order_value - discount) AS final_amount;
END //

DELIMITER ;
