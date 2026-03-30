# Data Quality Report

## Summary
Real-world dataset with nulls, duplicates, and referential issues.

## Key Issues
1. Missing order approval timestamps
2. Missing product categories
3. Duplicate geolocation rows
4. Duplicate customers (by customer_unique_id)
5. Orphan orders (no matching customer)
6. Orphan order_items (missing products)
7. Payment mismatch (order_items vs order_payments)
8. Invalid review scores (outside 1–5)
9. Missing review comments
10. Inconsistent customer locations for same unique id

## Impact
- Affects reporting accuracy
- Breaks joins and integrity
- Misleads financial metrics

## Actions
- Deduplication using ROW_NUMBER
- Referential checks with LEFT JOIN
- Validation constraints (CHECK)
