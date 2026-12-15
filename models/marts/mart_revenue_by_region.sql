select
    region,
    cast(count(*) as number(18,0)) as order_count,
    cast(sum(order_amount) as number(18,2)) as total_revenue
from {{ ref('fct_order') }}
group by region