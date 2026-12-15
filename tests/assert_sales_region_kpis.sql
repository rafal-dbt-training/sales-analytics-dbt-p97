{{ config(severity='error') }}

with expected as (
    select
        column1::varchar as region,
        column2::number(38,0) as order_count,
        column3::number(18,2) as total_revenue
    from values
        ('NORTH', 3, 230.00),
        ('SOUTH', 1, 50.00)
),

actual_grouped as (
    select
        region,
        order_count,
        total_revenue,
        count(*) as occurrences
    from {{ ref('mart_revenue_by_region') }}
    group by
        region,
        order_count,
        total_revenue
)

select
    coalesce(a.region, e.region) as region,
    a.order_count as actual_order_count,
    e.order_count as expected_order_count,
    a.total_revenue as actual_total_revenue,
    e.total_revenue as expected_total_revenue,
    coalesce(a.occurrences, 0) as actual_occurrences
from expected as e
full outer join actual_grouped as a
    on a.region = e.region
   and a.order_count = e.order_count
   and a.total_revenue = e.total_revenue
where e.region is null
   or a.occurrences is distinct from 1