# Exploratory Data Analysis (EDA)

Companion documents:
- `README.md` for project setup and execution
- `README_DATA_MODELING.md` for modeling architecture and design choices

## Table of Contents

- [1. EDA Objective](#1-eda-objective)
- [2. Source Inventory and Row Counts](#2-source-inventory-and-row-counts)
- [3. Table-by-Table Findings](#3-table-by-table-findings)
- [4. Cross-Table Business Observations](#4-cross-table-business-observations)
- [5. EDA-Driven Modeling Decisions](#5-eda-driven-modeling-decisions)
- [6. Data Risks and Mitigations](#6-data-risks-and-mitigations)
- [7. EDA Conclusion](#7-eda-conclusion)

## 1. EDA Objective

Before implementing transformations, the EDA focused on:

- source table grain
- key integrity and null behavior
- event behavior over time
- business semantics implied by fields

These findings directly informed model grain, join strategy, and funnel KPI mapping.

## 2. Source Inventory and Row Counts

Observed from `raw_data/*.csv`:

- `activity`: 4,579 rows
- `activity_types`: 4 rows
- `deal_changes`: 15,406 rows
- `fields`: 4 rows
- `stages`: 9 rows
- `users`: 1,787 rows

## 3. Table-by-Table Findings

### 3.1 `activity`

Grain:
- activity-level event record

Key observations:
- Stores scheduled activities or tasks associated with deals.
- `activity_id` unique count is lower than row count (11 repeated IDs observed).
- unique `deal_id` count: 4,572
- `done` behaves as a clean boolean
- records are time-oriented via `due_to`

Modeling implication:
- preserve event-level rows in bronze and silver
- avoid forcing `activity_id` as a strict single-column business key

### 3.2 `activity_types`

Grain:
- one row per activity type

Key observations:
- very small reference table (4 rows)
- suitable as a stable lookup
- `active` is categorical (`Yes`/`No`)

Modeling implication:
- normalize activity type keys in bronze
- join in silver for readable activity labels

### 3.3 `deal_changes`

Grain:
- one row per field-change event

Key observations:
- Event log capturing changes to selected deal attributes over time.
- All deals exhibit repeated lifecycle sequences (creation → ownership → stage transitions → closure)
- Multiple field changes for the same deal share identical timestamps(time only), likely due to transactional updates or extraction resolution.
- deal_ids (e.g., 399956, 851850, 554294, 556338) exhibit repeated lifecycle sequences including multiple add_time events. This likely indicates ingestion duplication or event replay.
- 1,995 unique deals
- observed field keys: `add_time`, `user_id`, `stage_id`, `lost_reason`
- primary source for lifecycle history
- `new_value` is polymorphic (timestamp/id/code as text)

Modeling implication:
- cast `new_value` by `field_key` context in silver
- use for both snapshot logic (`silver_deals`) and event history (`silver_deal_stage_transitions`)

### 3.4 `fields`

Grain:
- one row per tracked field metadata record

Key observations:
- options for enumerated fields are stored as JSON-like payloads
- contains lost reason option definitions

Modeling implication:
- parse options into `silver_lost_reason_lookup` for business-readable loss analytics

### 3.5 `stages`

Grain:
- one row per pipeline stage

Key observations:
- stage IDs align with ordered funnel progression
- names span `Lead Generation` to `Renewal/Expansion`

Modeling implication:
- stage to funnel mapping can be implemented explicitly and deterministically

### 3.6 `users`

Grain:
- one row per user

Key observations:
- Observed a small number of duplicate email addresses; email should not be treated as a unique key
- suitable for ownership/assignment enrichment
- supports future user-level performance analysis

Modeling implication:
- enforce key relationships via model tests where applicable

## 4. Cross-Table Business Observations

1. Funnel logic is hybrid:
- stage transitions represent main funnel progression
- activities represent call-specific sub-steps

2. Snapshot and event analytics must stay separate:
- snapshot example: `silver_deals`
- event example: `silver_deal_stage_transitions`

3. Source edge cases exist:
- repeated identifiers in event tables
- potential lifecycle ambiguity if IDs are reused

4. Loss analysis requires decoding:
- raw lost reason values must be mapped through field metadata

## 5. EDA-Driven Modeling Decisions

1. Adopt layered architecture:
- bronze for source-conformed cleanup
- silver for reusable entities/events
- reporting for KPI output

2. Preserve event history:
- avoid collapsing stage/activity history aggressively

3. Add explicit contracts:
- accepted-values tests for funnel labels
- relationship tests for key references

4. Use incremental processing:
- merge + lookback approach for high-volume event models

## 6. Data Risks and Mitigations

Risk:
- mixed semantics in event identifiers and polymorphic value fields

Mitigation:
- field-context casting in silver
- grain-aligned merge keys

Risk:
- metric drift from implicit funnel interpretation

Mitigation:
- explicit step/KPI mapping in reporting model
- accepted-values tests on final outputs

Risk:
- non-readable loss codes in raw data

Mitigation:
- `silver_lost_reason_lookup` plus enriched loss fields in `silver_deals`

## 7. EDA Conclusion

The dataset is analytics-ready when modeled as an event-oriented CRM extract rather than a fully normalized transactional system.
The implemented design addresses this through:

- event-preserving silver models
- explicit funnel contracts
- tested reporting outputs
