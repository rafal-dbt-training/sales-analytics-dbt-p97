{{ config(severity='error') }}

-- depends_on: {{ ref('mart_revenue_by_region') }}

-- Complete, runnable assertion.
-- M7 TASK: make the two expected total expressions literal
-- K3 constants, without changing their meaning.

with kpi_violations as (
    select 'KPI_VALUES' as failure
    from {{ ref('mart_revenue_by_region') }}
    having count(*) <> 2
        or coalesce(count_if(
            region = 'NORTH'
            and order_count = 3
            and total_revenue = 230.00
        ), 0) <> 1
        or coalesce(count_if(
            region = 'SOUTH'
            and order_count = 1
            and total_revenue = 50.00
        ), 0) <> 1
        or coalesce(sum(order_count), 0) <> 4
        or coalesce(sum(total_revenue), 0) <> 280.00
),
column_violations as (
    select 'COLUMN_CONTRACT' as failure
    from {{ target.database }}.INFORMATION_SCHEMA.COLUMNS
    where TABLE_CATALOG = upper('{{ target.database }}')
      and TABLE_SCHEMA = upper('{{ target.schema }}')
      and TABLE_NAME = 'MART_REVENUE_BY_REGION'
    having count(*) <> 3
        or coalesce(count_if(
            COLUMN_NAME = 'REGION'
            and ORDINAL_POSITION = 1
        ), 0) <> 1
        or coalesce(count_if(
            COLUMN_NAME = 'ORDER_COUNT'
            and ORDINAL_POSITION = 2
        ), 0) <> 1
        or coalesce(count_if(
            COLUMN_NAME = 'TOTAL_REVENUE'
            and ORDINAL_POSITION = 3
        ), 0) <> 1
)
select failure from kpi_violations
union all
select failure from column_violations