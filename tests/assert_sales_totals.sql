{{ config(severity='error') }}

with actual as (
    select
        count(*) as order_count,
        coalesce(sum(order_amount), 0)::number(18,2) as total_revenue
    from {{ ref('fct_order') }}
)

select
    order_count,
    total_revenue
from actual
where order_count is distinct from 4
   or total_revenue is distinct from 280.00::number(18,2)