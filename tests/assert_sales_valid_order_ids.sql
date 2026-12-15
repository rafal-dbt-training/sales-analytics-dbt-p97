{{ config(severity='error') }}

with expected as (
    select
        column1::number(38,0) as order_id,
        1 as expected_count
    from values
        (1001),
        (1002),
        (1004),
        (1005)
),

actual as (
    select
        order_id,
        count(*) as actual_count
    from {{ ref('fct_order') }}
    group by order_id
)

select
    coalesce(a.order_id, e.order_id) as order_id,
    a.actual_count,
    e.expected_count
from actual as a
full outer join expected as e
    on a.order_id = e.order_id
where a.order_id is null
   or e.order_id is null
   or a.actual_count is distinct from e.expected_count