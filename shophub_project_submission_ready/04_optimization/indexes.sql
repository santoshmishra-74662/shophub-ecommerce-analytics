-- 04_optimization/indexes.sql

CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE INDEX idx_payments_order ON order_payments(order_id);
CREATE INDEX idx_products_id ON products(product_id);
