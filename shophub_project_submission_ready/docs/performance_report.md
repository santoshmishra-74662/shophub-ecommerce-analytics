# Performance Optimization Report

## Baseline
EXPLAIN showed full table scans (type = ALL) on joins.

## Optimizations
- Added B-Tree indexes:
  - orders(customer_id)
  - order_items(order_id)
  - order_payments(order_id)
  - products(product_id)

## Result
- Join type improved to ref/index
- Reduced scanned rows
- Faster aggregation

## Conclusion
Indexing significantly improved query performance and scalability.
