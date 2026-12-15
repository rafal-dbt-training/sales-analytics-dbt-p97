{{ config(severity='error') }}

-- MANDATORY M9
-- Return violating rows; zero rows means PASS.
-- Complete expected rows and failure predicates.
-- No trailing semicolon.

with expected as (

    select
        column1::date as order_month,
        column2::varchar as region,
        column3::number(38, 0) as order_count,
        column4::number(18, 2) as total_revenue

    from values
        ('2026-10-01', 'NORTH', 3, 230.00),
        ('2026-10-01', 'SOUTH', 1, 50.00)

),

actual as (

    select
        order_month,
        region,
        count(*) as physical_rows,
        sum(order_count) as order_count,
        sum(total_revenue)::number(18, 2) as total_revenue

    from {{ ref('mart_monthly_revenue_by_region') }}

    group by
        order_month,
        region

)

select
    coalesce(e.order_month, a.order_month) as order_month,
    coalesce(e.region, a.region) as region,
    e.order_count as expected_count,
    a.order_count as actual_count,
    e.total_revenue as expected_revenue,
    a.total_revenue as actual_revenue,
    a.physical_rows

from expected e

full outer join actual a
    on e.order_month = a.order_month
   and e.region = a.region

where
    a.physical_rows is null
    or e.order_month is null
    or a.physical_rows <> 1
    or a.order_count is distinct from e.order_count
    or a.total_revenue is distinct from e.total_revenue