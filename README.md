# Pipedrive Analytics Engineering Assessment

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
- [4. Local Setup](#4-local-setup)
- [5. Run dbt](#5-run-dbt)
- [6. Models](#6-models)
- [7. Data Quality](#7-data-quality)
- [8. Troubleshooting](#8-troubleshooting)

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

## 4. Local Setup

### Option A: Bootstrap Postgres with Docker

Start database and load CSVs:

```bash
docker compose up -d db
docker compose run --rm data_loader
```

What this does:
- `db` starts Postgres on `localhost:5432`
- `init.sql` creates raw tables in database `postgres`
- `raw_data/load_data.sh` copies CSV data into raw tables

### Option B: Use Existing Postgres

If you already have a Postgres instance:
- create the six raw tables from `init.sql`
- load CSVs from `raw_data/*.csv` into matching table names
- update `profiles.yml` if connection settings differ

Current local profile defaults:
- host: `localhost`
- port: `5432`
- db: `postgres`
- user: `admin`
- password: `admin`
- schema: `public`

## 5. Run dbt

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

## 6. Models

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

## 7. Data Quality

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

## 8. Troubleshooting

- `relation does not exist`: verify raw tables are loaded, then run `dbt build`.
- wrong schema/target: check `profiles.yml` and project profile name in `dbt_project.yml`.
- failing accepted-values test: inspect source domain drift before changing model contracts.
- incremental anomalies after logic changes: run `dbt build --full-refresh`.

## License

This repository is intended for assessment/interview evaluation use.
