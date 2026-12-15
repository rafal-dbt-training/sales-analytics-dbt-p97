{% docs sales_business_rules %}

## Valid-order eligibility

An order contributes to validated revenue only when all three conditions hold:

1. Its normalized `order_status` is `COMPLETE`.
2. Its `order_amount` is greater than or equal to zero.
3. Its `customer_id` matches an existing customer in `dim_customer`.

The RAW source column is named `status`. The staging model normalizes it to `order_status`.

The `fct_order` model applies the status and amount filters and uses an inner join to the customer dimension to enforce the existing-customer requirement.

## Exclusions and traceability

For the fixed training fixture:

- Order 1003 is `CANCELLED`. Cancellation is a legitimate business event, but the order is excluded from this revenue KPI.
- Order 1006 is excluded because customer 999 has no match among customers 101, 102 and 103 in the dimension.
- Order 1007 has an amount of -10.00 and fails the non-negative reporting rule.

All seven recorded orders remain available in RAW and in `stg_orders` for investigation.

The RAW warning tests identify the known customer-reference and negative-amount defects. Warnings do not make those records eligible for validated revenue.

## Published usage

`fct_order` contains only eligible orders and is the direct input to `mart_revenue_by_region`.

The regional mart aggregates validated order counts and revenue by customer reporting region.

Changing the eligibility rule can change published order counts and revenue. Before doing so, review the existing data tests, downstream model dependencies and declared reporting consumers.

{% enddocs %}