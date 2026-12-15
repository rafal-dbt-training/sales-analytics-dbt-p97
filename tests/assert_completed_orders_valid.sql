{{ config(severity='warn') }}

select o.order_id, o.customer_id, o.status, o.order_amount
from {{ source('sales_raw', 'raw_orders') }} as o
left join {{ source('sales_raw', 'raw_customers') }} as c
    on o.customer_id = c.customer_id
where o.status = 'COMPLETE'
  and (c.customer_id is null or o.order_amount < 0)