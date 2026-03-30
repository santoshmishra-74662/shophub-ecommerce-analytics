# Data Dictionary

## customers
- customer_id (VARCHAR, PK): Unique identifier for each customer
- customer_unique_id (VARCHAR): Global customer id across orders
- customer_zip_code_prefix (INT): Zip code prefix
- customer_city (VARCHAR): City
- customer_state (VARCHAR): State

## orders
- order_id (VARCHAR, PK)
- customer_id (VARCHAR, FK -> customers.customer_id)
- order_status (VARCHAR)
- order_purchase_timestamp (DATETIME)
- order_approved_at (DATETIME)
- order_delivered_carrier_date (DATETIME)
- order_delivered_customer_date (DATETIME)
- order_estimated_delivery_date (DATETIME)

## order_items
- order_id (VARCHAR, FK)
- order_item_id (INT)
- product_id (VARCHAR, FK)
- seller_id (VARCHAR, FK)
- shipping_limit_date (DATETIME)
- price (DECIMAL)
- freight_value (DECIMAL)

## products
- product_id (VARCHAR, PK)
- product_category_name (VARCHAR)
- product_name_length (INT)
- product_description_length (INT)
- product_photos_qty (INT)
- product_weight_g (INT)
- product_length_cm (INT)
- product_height_cm (INT)
- product_width_cm (INT)

## sellers
- seller_id (VARCHAR, PK)
- seller_zip_code_prefix (INT)
- seller_city (VARCHAR)
- seller_state (VARCHAR)

## order_payments
- order_id (VARCHAR, FK)
- payment_sequential (INT)
- payment_type (VARCHAR)
- payment_installments (INT)
- payment_value (DECIMAL)

## order_reviews
- review_id (VARCHAR, PK)
- order_id (VARCHAR, FK)
- review_score (INT 1–5)
- review_comment_title (VARCHAR)
- review_comment_message (TEXT)
- review_creation_date (DATETIME)
- review_answer_timestamp (DATETIME)

## geolocation
- geolocation_zip_code_prefix (INT)
- geolocation_lat (DECIMAL)
- geolocation_lng (DECIMAL)
- geolocation_city (VARCHAR)
- geolocation_state (VARCHAR)
