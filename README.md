# Enpal Analytics Engineering Assessment

## Overview

This dbt project models Pipedrive CRM data into a clean, layered analytics structure.
The primary deliverable is `rep_sales_funnel_monthly` — a monthly sales funnel report —
but the data layers are designed to support any future CRM reporting needs.

## Data Source

Raw Pipedrive data is loaded into a local PostgreSQL database via Docker. Tables:

| Table | Description |
|---|---|
| `deal_changes` | Append-only event log of every field change on every deal |
| `stages` | Pipeline stage lookup (id → name) |
| `activity` | Sales activities (calls, meetings) linked to deals |
| `activity_types` | Activity type definitions |
| `users` | Sales agents (not clients) |
| `fields` | Field metadata including value option mappings for categorical fields |

**Key insight:** There is no `deals` table. Deal state is fully reconstructed
from the `deal_changes` event log — each row is one field mutation
(e.g. `stage_id` changed, `user_id` reassigned). `int_deals` rebuilds current
state by taking the latest value of each field per deal.

## Project Structure

```
models/
├── staging/                   # 1-to-1 with source tables. Light cleaning only.
│   ├── _sources.yml
│   ├── _staging.yml
│   ├── stg_pipedrive__deal_changes.sql
│   ├── stg_pipedrive__stages.sql
│   ├── stg_pipedrive__activity.sql
│   ├── stg_pipedrive__activity_types.sql
│   ├── stg_pipedrive__users.sql
│   └── stg_pipedrive__fields.sql
│
├── intermediate/              # Business logic: reconstruction, joins, funnel events.
│   ├── _intermediate.yml
│   ├── int_field_value_options.sql   # Unpivots field metadata JSON into rows
│   ├── int_deals.sql                 # Reconstructed deal state from event log
│   ├── int_funnel_entries.sql        # First entry per (deal, funnel_step)
│   └── int_deal_stage_history.sql    # Full stage history with entered_at / exited_at
│
└── reporting/                 # Final models for dashboards and stakeholders.
    ├── _reporting.yml
    └── rep_sales_funnel_monthly.sql
```

## Funnel Logic

The sales funnel has 11 steps from two sources:

| Step | Name | Source |
|---|---|---|
| 1 | Lead Generation | `deal_changes` stage_id = 1 |
| 2 | Qualified Lead | `deal_changes` stage_id = 2 |
| 2.1 | Sales Call 1 | `activity` type = meeting (completed only) |
| 3 | Needs Assessment | `deal_changes` stage_id = 3 |
| 3.1 | Sales Call 2 | `activity` type = sc_2 (completed only) |
| 4 | Proposal/Quote Preparation | `deal_changes` stage_id = 4 |
| 5 | Negotiation | `deal_changes` stage_id = 5 |
| 6 | Closing | `deal_changes` stage_id = 6 |
| 7 | Implementation/Onboarding | `deal_changes` stage_id = 7 |
| 8 | Follow-up/Customer Success | `deal_changes` stage_id = 8 |
| 9 | Renewal/Expansion | `deal_changes` stage_id = 9 |

**Stage label resolution:** Labels are NOT hardcoded. Resolved dynamically via
`int_field_value_options` which unpivots `fields.field_value_options` JSONB.
Renaming a stage in Pipedrive propagates automatically.

**Counting rule:** A deal is counted once per step using the **first** entry time,
preventing double-counting when deals cycle back through stages.

**Activity counting rule:** Only `is_done = true` activities count as funnel entry.
A scheduled but uncompleted call does not constitute entering a funnel step.

## Exploratory Analysis & Data Quality

All checks performed directly on source tables before modeling.

### 1. Structure & Row Counts

| Table | Rows | Natural PK | Nulls |
|---|---|---|---|
| `deal_changes` | 15,406 | `(deal_id, changed_field_key, change_time)` — verified unique | 0 ✅ |
| `activity` | 4,579 | `(activity_id, deal_id)` — activity_id alone non-unique | 0 ✅ |
| `users` | — | `user_id` — unique ✅ | 0 ✅ |
| `stages`, `fields`, `activity_types` | small, visually verified | obvious PKs, unique ✅ | 0 ✅ |

`deal_changes` contains 1,995 unique deals across 4 field types:
`stage_id` (8,906) · `user_id` (2,500) · `add_time` (2,000) · `lost_reason` (2,000)

### 2. Referential Integrity

| FK | → | Result | Vice Versa |
|---|---|---|---|
| `activity.type` | `activity_types.type` | 0 invalid ✅ | 0 unused ✅ |
| `activity.assigned_to_user` | `users.id` | 0 invalid ✅ | 137 users without activities — ok |
| `activity.deal_id` | `deal_changes.deal_id` | **4,564 orphans ⚠️** | 1,987 deals without activities — ok |
| `deal_changes` user_id | `users.id` | 0 invalid ✅ | 440 users not in deal_changes — ok |
| `deal_changes` stage_id | `stages.stage_id` | 0 invalid ✅ | 0 unused stages ✅ |
| `deal_changes` lost_reason | `fields.field_value_options` | 0 invalid ✅ | 0 unused options ✅ |

Categorical fields (`stage_id`, `lost_reason`) validated against `fields.field_value_options` JSONB.
`add_time` and `user_id` have no options — validated via type cast and relationship tests.

### 3. Distribution Analysis

| Table | Column | Finding |
|---|---|---|
| `activity` | `type` | 4 types, roughly equal (~1,100–1,177 each) |
| `activity` | `done` | 50/50 true/false |
| `activity_types` | `active` | 3 active, 1 inactive (`follow_up`) — has historical records, expected CRM behaviour |
| `deal_changes` | `stage_id` | Classic funnel drop-off: 2,000 → 325 (~16% full conversion) |
| `deal_changes` | `lost_reason` | Equal distribution across 5 reasons (~400 each) |

### 4. Temporal Ranges

All timestamps verified via MIN/MAX — no future dates, no pre-2020 values. ✅

**Anomaly:** 4 activity records where `due_to < deal add_time`:

```sql
SELECT a.deal_id, a.type, a.due_to, dc.change_time AS deal_created
FROM activity a
INNER JOIN deal_changes dc
    ON a.deal_id = dc.deal_id AND dc.changed_field_key = 'add_time'
WHERE a.due_to < dc.change_time;
-- 2 records: sc_2 (funnel step 3.1) ⚠️
-- 2 records: after_close_call / follow_up — not in funnel, irrelevant
```

**Handling:** excluded via `AND a.due_at >= d.created_at` in `int_funnel_entries`.
Exclusion preferred over imputation — 2 records, statistically negligible.

### 5. Business Logic

| Check | Result |
|---|---|
| All deals start at stage 1 | 1,995/1,995 ✅ |
| Deals with stage_id but no add_time | 0 ✅ |
| Deals with no stage transitions at all | 0 ✅ |
| Stage regression (backward movement) | 8 deals ⚠️ — expected CRM behaviour, handled via `min(entered_at)` |
| Stage skipping (gap > 1) | 2,502 transitions (~28%) — normal non-linear sales behaviour |
| Time between stage transitions | min ~11min · avg 15 days · max 35 days ✅ |

```sql
-- regression: 8 deals
WITH stage_transitions AS (
    SELECT deal_id, new_value::int AS stage_id,
           LAG(new_value::int) OVER (PARTITION BY deal_id ORDER BY change_time) AS prev_stage
    FROM deal_changes WHERE changed_field_key = 'stage_id'
)
SELECT * FROM stage_transitions WHERE stage_id < prev_stage;

-- gap distribution: 2,502 transitions with gap > 1
WITH stage_transitions AS (
    SELECT deal_id, new_value::int AS stage_id,
           LAG(new_value::int) OVER (PARTITION BY deal_id ORDER BY change_time) AS prev_stage
    FROM deal_changes WHERE changed_field_key = 'stage_id'
)
SELECT stage_id - prev_stage AS gap, COUNT(*)
FROM stage_transitions
WHERE prev_stage IS NOT NULL AND stage_id - prev_stage > 1
GROUP BY gap ORDER BY gap;
```

## Setup

```bash
# 1. Start the database
docker compose up -d

# 2. Run all models
dbt run

# 3. Run specific layer only
dbt run --select staging.*
dbt run --select intermediate.*
dbt run --select reporting.*

# 4. Run tests
dbt test
```

All models are built in the `public_pipedrive_analytics` schema.

## Output: `rep_sales_funnel_monthly`

| Column | Type | Description |
|---|---|---|
| `month` | date | First day of the calendar month |
| `kpi_name` | text | Human-readable funnel step name (from field metadata) |
| `funnel_step` | text | Step identifier, preserves sub-step notation ('2.1', '3.1') |
| `deals_count` | bigint | Unique deals that entered this step in this month |

## Key Design Decisions

- **Schema defined once** in `dbt_project.yml` at project level — no duplication per layer.
- **`int_field_value_options`** — single source of truth for categorical field labels. Eliminates hardcoding across all downstream models.
- **`is_done = true` filter** — only completed activities count as funnel entry. Scheduled but unfinished calls are excluded.
- **`is_lost` flag in `int_deals`** — explicit boolean for easy filtering in conversion and win/loss reports, no need to check `lost_reason IS NOT NULL` everywhere.
- **`int_deal_stage_history`** — full transition history with `entered_at`/`exited_at` enables time-in-stage, bottleneck detection, and cohort analysis without reprocessing raw data.
- **`entry_year` in `int_funnel_entries`** — pre-computed for YoY analysis without recalculation downstream.
- **`int_funnel_entries` is the core reusable model** — conversion rates, drop-off, cohort funnels all build directly on top.
- **Inner join as data quality gate** — invalid stage_ids and orphaned activities excluded and documented.
- **Exclusion over imputation** — 2 activity records with `due_to < add_time` excluded, not corrected.
- **No synthetic stage-1 entry from add_time** — verified that all 1,995 deals have an explicit `stage_id=1` record in `deal_changes` (exploratory check: first stage per deal, all returned 1). Adding a virtual entry would increase complexity with zero benefit for this dataset.
- **Empty JSON array guard in `int_field_value_options`** — `jsonb_array_length > 0` check prevents errors if a field with an empty options array is added in future.
- **Composite uniqueness test on `int_funnel_entries`** — `(deal_id, funnel_step)` tested as unique to guarantee correctness of first-entry deduplication logic.
