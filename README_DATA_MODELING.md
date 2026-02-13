# Data Modeling and Engineering Design

Companion documents:
- `README.md` for setup and execution
- `README_EDA.md` for source-level exploration evidence

## Table of Contents

- [1. Modeling Objective](#1-modeling-objective)
- [2. Architecture Overview](#2-architecture-overview)
- [3. Layer-by-Layer Design](#3-layer-by-layer-design)
- [4. Funnel Metric Design](#4-funnel-metric-design)
- [5. Incremental Processing Strategy](#5-incremental-processing-strategy)
- [6. Data Contracts and Quality Gates](#6-data-contracts-and-quality-gates)
- [7. Assumptions and Known Limitations](#7-assumptions-and-known-limitations)
- [8. Future KPI Opportunities](#8-future-kpi-opportunities)

## 1. Modeling Objective

This dbt design targets one reporting deliverable:
- `rep_sales_funnel_monthly` with columns `month`, `kpi_name`, `funnel_step`, `deals_count`

The design goals are:
1. Keep event fidelity for stage/activity timeline analysis.
2. Provide a clean deal snapshot for "current state" use cases.
3. Centralize KPI logic so funnel definitions are explicit and testable.
4. Scale event-heavy transformations with incremental models.

## 2. Architecture Overview

The project follows a medallion-style flow:

- Source tables (`public.activity`, `public.deal_changes`, etc.)
- `bronze_*`: source-conformed staging models
- `silver_*`: reusable business entities and event facts
- `rep_sales_funnel_monthly`: final reporting mart

High-level lineage:
- `deal_changes -> bronze_deal_changes -> silver_deals`
- `deal_changes -> bronze_deal_changes -> silver_deal_stage_transitions -> rep_sales_funnel_monthly`
- `activity + activity_types -> bronze_activities + bronze_activity_types -> silver_deal_activities -> rep_sales_funnel_monthly`
- `fields -> bronze_fields -> silver_lost_reason_lookup -> silver_deals`
- Schema targeting is standardized via the custom macro `macros/generate_schema_name.sql`.

## 3. Layer-by-Layer Design

### Bronze (`models/staging`)

Purpose:
- Standardize data types, names, and null handling.
- Keep source behavior intact (no business aggregation).

Models:
- `bronze_activities`
- `bronze_activity_types`
- `bronze_deal_changes`
- `bronze_fields`
- `bronze_stages`
- `bronze_users`

Examples of standardization:
- `change_time -> changed_at` in `bronze_deal_changes`
- normalization of `changed_field_key` into lowercase trimmed `field_key`
- empty string cleanup via `nullif(trim(...), '')`

### Silver (`models/intermediate`)

Purpose:
- Expose reusable, business-ready datasets at explicit grain.

Models and grain:

1. `silver_deals`
- Grain: one row per `deal_id`.
- Built from latest `deal_changes` events.
- Exposes `created_at`, `current_owner_user_id`, `current_stage_id`, `current_stage_name`, loss fields.
- Enriches loss semantics through `silver_lost_reason_lookup`.

2. `silver_deal_stage_transitions`
- Grain: one row per stage-entry event (`deal_id`, `stage_id`, `transitioned_at`).
- Preserves repeated entries into the same stage.
- Used for stage-driven funnel steps.

3. `silver_deal_activities`
- Grain: activity event row (`activity_id`, `deal_id`, `due_at` merge key).
- Joins activity types for readable labels.
- Used for activity-driven funnel steps.

4. `silver_lost_reason_lookup`
- Grain: one row per lost reason option ID.
- Built by parsing JSON option payloads from `bronze_fields` (`field_key = 'lost_reason'`).

### Reporting (`models/reporting`)

Model:
- `rep_sales_funnel_monthly`

Grain:
- one row per `month + funnel_step + kpi_name`

Current observed output size:
- `154` (14 months * 11 funnel steps) rows generated for the provided dataset (run-specific; row count changes with date range and source updates).
- Observed reporting month range: `2024-01-01` to `2025-02-01` (`month` is stored as first day of month).
- This output is designed to support month-over-month funnel KPI trend and change analysis.

Computation pattern:
- Build explicit funnel step mapping CTE (`funnel_steps`).
- Union stage events and completed activity events.
- Count distinct deals per month and step.
- Scaffold all month/step combinations and zero-fill missing counts.

## 4. Funnel Metric Design

`rep_sales_funnel_monthly` uses explicit step contracts:

- Stage-driven:
  - `Step 1` -> `Lead Generation` (stage 1)
  - `Step 2` -> `Qualified Lead` (stage 2)
  - `Step 3` -> `Needs Assessment` (stage 3)
  - `Step 4` -> `Proposal/Quote Preparation` (stage 4)
  - `Step 5` -> `Negotiation` (stage 5)
  - `Step 6` -> `Closing` (stage 6)
  - `Step 7` -> `Implementation/Onboarding` (stage 7)
  - `Step 8` -> `Follow-up/Customer Success` (stage 8)
  - `Step 9` -> `Renewal/Expansion` (stage 9)

- Activity-driven:
  - `Step 2.1` -> `Sales Call 1` (completed activity)
  - `Step 3.1` -> `Sales Call 2` (completed activity)


## 5. Incremental Processing Strategy

Incremental models:
- `silver_deal_stage_transitions`
- `silver_deal_activities`

Config used:
- `materialized='incremental'`
- `incremental_strategy='merge'`
- composite `unique_key` aligned to each model grain

Late-arriving data handling:
- Both models use a configurable lookback window:
  - `var('incremental_lookback_days', 30)`
- On incremental runs, records newer than `max(event_time) - lookback` are reprocessed.

Implication:
- Efficient for large event logs while still resilient to delayed updates.

## 6. Data Contracts and Quality Gates

Tests are defined in:
- `models/staging/_bronze__sources.yml`
- `models/staging/_bronze__models.yml`
- `models/intermediate/_silver__models.yml`
- `models/reporting/_gold__models.yml`

Contract coverage includes:
- `not_null` on required columns
- `unique` on stable dimensions/keys
- `relationships` across key joins
- `accepted_values` for controlled domains

Final model guardrails (`rep_sales_funnel_monthly`):
- constrained allowed values for `kpi_name`
- constrained allowed values for `funnel_step`
- non-null contract for all required output columns

## 7. Assumptions and Known Limitations

Assumptions:
1. `deal_changes` is the system of record for lifecycle events.
2. `stage_id` values 1-9 represent ordered funnel progression.
3. Sales call KPIs are represented by activity names `Sales Call 1` and `Sales Call 2`.

Known limitations:
1. `deal_id` can represent repeated lifecycles in source history; this model does not split into lifecycle instances.
2. `silver_deals` chooses latest owner/stage/lost reason by `changed_at desc`; ties at identical timestamps are not fully deterministic.
3. Incremental models depend on event timestamps (`changed_at`, `due_at`); very old late corrections beyond lookback need `--full-refresh`.

## 8. Future KPI Opportunities

The refined bronze/silver/reporting layers create a strong base for deeper sales analytics. Below are practical KPI ideas that can be added with minimal remodeling.

### Conversion and Funnel Efficiency

1. Stage-to-stage conversion rate
- Example: `% of deals that moved from Step 3 to Step 4`.
- Source base: `silver_deal_stage_transitions`.

2. End-to-end funnel conversion
- Example: `% of deals reaching Step 9 after entering Step 1`.
- Source base: `silver_deal_stage_transitions` + `rep_sales_funnel_monthly`.

3. Activity-assisted conversion
- Example: conversion uplift when `Sales Call 1` is completed before entering Step 3.
- Source base: `silver_deal_activities` + `silver_deal_stage_transitions`.

### Velocity and Cycle-Time KPIs

1. Time in stage
- Median/percentile days between consecutive stage entries.
- Helps identify bottleneck steps.

2. Time to close / time to loss
- `days_to_lost` is already available in `silver_deals` (`created_at` -> `lost_at`) and can be used now for loss-cycle analysis.
- Future extension: add a win-side duration metric (for example, `days_to_won`) once a reliable won-state definition is introduced.



### Loss and Risk Analytics

1. Lost reason trend KPI
- Monthly distribution of `lost_reason_name`.
- Source base: `silver_deals` + `silver_lost_reason_lookup`.

2. Early warning risk KPI
- Share of deals stalled beyond threshold days in a stage.


### Data Product Extensions

1. Lifecycle instance modeling
- Split repeated lifecycles under the same `deal_id` into lifecycle IDs for cleaner journey analytics.

### Suggested Next Build Order

1. Add stage conversion and stage-duration marts (highest immediate business value).
2. Add lifecycle models to improve long-horizon forecasting and retention-style analysis.
