-- 01_schema/constraints.sql
-- Additional constraints and uniqueness

ALTER TABLE customers
    ADD CONSTRAINT uq_customer UNIQUE (customer_unique_id, customer_zip_code_prefix);
