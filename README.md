# Enpal Senior Analytics Engineering Assessment

`dbt` project on `Postgres` that transforms raw Pipedrive extracts into a monthly sales funnel dataset.

Primary output model:
- `rep_sales_funnel_monthly`
- required columns: `month`, `kpi_name`, `funnel_step`, `deals_count`

Companion documents:
- `README_EDA.md` for source analysis and findings
- `README_DATA_MODELING.md` for design decisions and tradeoffs

## Table of Contents

- [1. Project Overview](#1-project-overview)
- [2. Data Flow](#2-data-flow)
- [3. Repository Structure](#3-repository-structure)
- [4. Run dbt](#4-run-dbt)
- [5. Models](#5-models)
- [6. Data Quality](#6-data-quality)
- [7. Troubleshooting](#7-troubleshooting)

## 1. Project Overview

The project follows a medallion-style layout:
- raw source tables in `public`
- source-conformed `bronze_*` models
- business-ready `silver_*` models
- final reporting model `rep_sales_funnel_monthly`

Business outcome:
- consistent monthly funnel tracking for stage progression and call-based funnel steps

## 2. Data Flow

High-level lineage is shown below (raw sources -> bronze -> silver -> reporting):

![Data Lineage](figures/Data_lineage.png)

## 3. Repository Structure

Key files and folders:
- `dbt_project.yml`: dbt project config
- `profiles.yml`: local Postgres target config
- `macros/generate_schema_name.sql`: custom dbt macro to control target schema naming
- `docker-compose.yml`: local Postgres + CSV loader bootstrap
- `init.sql`: raw table DDL
- `raw_data/`: source CSV files and loader script
- `models/staging/`: `bronze_*` models and source docs/tests
- `models/intermediate/`: `silver_*` business logic models
- `models/reporting/`: final reporting model and contract tests


## 4. Run dbt

From project root:

```bash
dbt deps
dbt run
dbt test
```

Or run everything in one command:

```bash
dbt build
```

Useful scoped runs:

```bash
dbt run --select models/staging
dbt run --select models/intermediate
dbt run --select rep_sales_funnel_monthly
```

Generate docs:

```bash
dbt docs generate
dbt docs serve
```

## 5. Models

### Sources

Defined in `models/staging/_bronze__sources.yml`:
- `activity`
- `activity_types`
- `deal_changes`
- `fields`
- `stages`
- `users`

### Bronze (`models/staging`)

- `bronze_activities`
- `bronze_activity_types`
- `bronze_deal_changes`
- `bronze_fields`
- `bronze_stages`
- `bronze_users`

Purpose:
- minimal cleanup, type normalization, naming standardization
- preserve source event behavior

### Silver (`models/intermediate`)

- `silver_deals` (snapshot: one row per deal)
- `silver_deal_stage_transitions` (event: one row per stage-entry event)
- `silver_deal_activities` (event: activity-level rows with type enrichment)
- `silver_lost_reason_lookup` (decoded lost-reason metadata)

Purpose:
- reusable business logic at explicit grains
- separation of current-state and event-history analytics

### Reporting (`models/reporting`)

- `rep_sales_funnel_monthly`

Purpose:
- monthly distinct deal counts by funnel step
- includes both stage-driven and activity-driven steps (`Step 2.1`, `Step 3.1`)

## 6. Data Quality

Tests are defined in:
- `models/staging/_bronze__sources.yml`
- `models/staging/_bronze__models.yml`
- `models/intermediate/_silver__models.yml`
- `models/reporting/_gold__models.yml`

Test types used:
- `not_null`
- `unique`
- `relationships`
- `accepted_values`

Final model contract checks include allowed values for:
- `kpi_name`
- `funnel_step`

## 7. Troubleshooting

- `relation does not exist`: verify raw tables are loaded, then run `dbt build`.
- failing accepted-values test: inspect source domain drift before changing model contracts.
- incremental anomalies after logic changes: run `dbt build --full-refresh`.

