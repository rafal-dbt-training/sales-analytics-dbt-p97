-- MANDATORY M9
-- Grain: one row per (order_month, region).
-- Input: existing valid-order fact only.
-- Required columns:
-- order_month DATE, region, order_count, total_revenue NUMBER(18,2).

select
    date_trunc('month', order_date)::date as order_month,
    region,
    count(*) as order_count,
    sum(order_amount)::number(18, 2) as total_revenue
from {{ ref('fct_order') }}
group by 1, 2