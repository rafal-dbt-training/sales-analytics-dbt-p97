# Sales Analytics — Collaboration Review Guide

## Branch and Review Rules

- Use `feature/<short-description>` for project changes.
- Changes reach main through a pull request and a review of its diff. In this course the author reviews their own pull request; a team can also require the approval of a second person.
- Do not commit secrets, private keys or generated dbt artifacts.
- In M6 and M7 a merge does not deploy to training PROD. From M8, merging to main starts the training PROD workflow automatically. Check its outcome and deployed revision.

## Focused dbt Review

1. Verify that fct_order preserves the valid-order rule and region column.
2. Verify that assert_sales_region_kpis checks the published regional mart.
3. Confirm that existing tests and expected RAW warnings are retained.

## One Risk Worth Reviewing

Check the inner join in fct_order.sql because a left join would admit order 1006 and inflate revenue by 20.00.