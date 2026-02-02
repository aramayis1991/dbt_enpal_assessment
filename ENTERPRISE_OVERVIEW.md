# Pipedrive Sales Funnel Analytics - Project Overview

## Project Summary
This project turns raw Pipedrive CRM exports into a clear, monthly view of how deals move through the sales funnel. It focuses on 9 main funnel stages, plus two important sub-steps where sales calls happen, so sales leaders can see exactly where deals progress and where they drop off.

At a high level, I built a small analytics stack that:
  - Loads Pipedrive CSV files into a PostgreSQL database.
  - Uses dbt to clean, join, and transform the data following a layered ELT approach.
  - Produces a single, reliable monthly funnel table that can be plugged into any BI tool.

## Key Objectives
  - Turn messy CSV exports into a structured, queryable data model.
  - Implement an ELT pipeline with dbt that is easy to maintain and extend.
  - Provide monthly funnel metrics (deal counts per stage) that are accurate and trustworthy.
  - Build in data quality checks so issues are caught early, not in the dashboard.

The project uses several Pipedrive exports:
  - deal_changes.csv with around 15,000 rows of deal lifecycle changes (core source for stages 1–9).
  - activity.csv with around 6,000 rows of sales activities, especially for the two sales call sub-steps.
  - Lookups such as stages.csv, activity_types.csv, and users.csv to enrich and standardize the data.
​
## How the Model Is Structured
I followed a three-layer dbt architecture:
  - **Staging**: Clean raw tables, standardize column names and types, and apply basic quality filters.
  - **Intermediate**: Implement business logic such as deal stage history, first time a deal enters a stage, and activity rollups by deal.
  - **Marts**: Provide the final, business-ready reporting table with monthly counts per funnel stage.
​
Some core models include:
  - **stg_pipedrive__*** for all cleaned source tables.
  - **int_deal_lifecycle** for the current status and metrics of each deal.
  - **int_deal_stage_history** for tracking the first time a deal enters each stage.
  - **int_activity_by_deal** for aggregating relevant activities.
  - **rep_sales_funnel_monthly** as the main funnel report for downstream analytics.

Funnel steps are modeled as:
1. Lead Generation
2. Qualified Lead (with 2.1 Sales Call 1)
3. Needs Assessment (with 3.1 Sales Call 2)
4. Proposal/Quote Preparation
5. Negotiation
6. Closing
7. Implementation/Onboarding
8. Follow-up/Customer Success
9. Renewal/Expansion

## Tech Stack and Quality
The stack is intentionally lightweight and familiar:
  - PostgreSQL as the warehouse.
  - dbt for transformations, tests, and documentation.
  - Docker to spin up a local database quickly.
  - Python (optional) to load CSVs if you prefer scripts over SQL or GUI imports.

To keep data quality high, I included:
  - A test suite covering schema, source data, and business logic, with more than 40 checks overall.
  - Validation of critical fields and types before they reach the reporting layer.
  - Logic to avoid duplicates and handle edge cases like NULL months or deals moving backwards in the funnel.
​
The final output table, rep_sales_funnel_monthly, contains:
  - month (reporting period)
  - kpi_name (funnel step name)
  - funnel_step (numeric step identifier, including sub-steps like 2.1 and 3.1)
  - deals_count (how many deals reached that step in that month)

## Implementation and Key Learnings
From an implementation perspective, the flow is straightforward for a user:
  - Start PostgreSQL via Docker.
  - Load the Pipedrive CSVs using psql, DBeaver.
  - Configure the dbt profile to point at the local Postgres instance.
  - Run dbt build to create all models and tests, then query the marts schema.

Along the way, I handled several real-world data issues:
  - **Boolean imports**: Pipedrive exports True/False strings; I first loaded them as text and then converted to proper booleans.
  - **Type mismatches**: I standardized casting so columns compared in queries share the same type.
  - **Double-counting**: Deals that move backwards in stages were being counted multiple times; I fixed this with a “first-entry only” window function.
  - **Over-counted activities**: Only completed activities (done = true) are included to avoid counting scheduled but never completed work.
  - **NULL month issues**: I filtered out records with missing month values early so aggregations are stable.

The final result is a fast, reliable monthly funnel table:
  - Build time around 0.8 seconds for a full refresh.
  - Query time around 0.12 seconds for a typical monthly slice.
  - All tests passing, with no critical data quality issues at the reporting level.

## Business Value and Insights
On the business side, the model surfaces how deals behave through the funnel over a 12‑month period. A typical month might look like:
  - High volume at Lead Generation, with noticeable drop‑offs at qualification and negotiation.
  - Strong performance in the core sales stages compared to industry benchmarks (higher win rates, slightly shorter sales cycles).
  - A clear weakness around renewals and expansion, where churn is visibly higher than desired.

The analysis points out:
  - The biggest problems are lead quality, negotiation, and renewals, where drop-off is most severe.
  - Strengths include a higher overall win rate and faster sales cycle than industry averages.
  - Opportunities include better lead scoring, more consistent scheduling of first calls, and a stronger customer success motion around renewal time.
​
From a value perspective, this project:
  - Replaces manual spreadsheet work with an automated monthly funnel view, saving several hours per month.
  - Improves accuracy by enforcing consistent business logic and tests instead of ad-hoc reporting.
  - Provides a solid foundation for future work like predictive scoring and more advanced revenue analytics.
​
Overall, it is a production-ready, documented sales funnel analytics solution that demonstrates both technical rigor (dbt, SQL, data modeling) and business impact.
