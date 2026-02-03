# Staging Layer

> **Purpose:** Type raw data and establish a clean contract boundary. No business logic.

---

## Models (5)

| Model | Purpose |
|-------|---------|
| `stg_deal_changes` | Typed boundary for deal change events |
| `stg_activity` | Typed boundary for activity log (lossless - all 4 types) |
| `stg_stages` | Lookup table for stage names |
| `stg_activity_types` | Lookup table for activity type names |
| `stg_users` | User dimension (not consumed yet, ready for future) |

---

## Design Principles

### Lossless
**Decision:** `stg_activity` passes ALL 4 activity types, not just `meeting` and `sc_2`.

**Rationale:**
- Staging answers "what does raw data look like?" (typing layer)
- Intermediate answers "which rows matter?" (business logic layer)
- Early filtering blocks future use cases (e.g., analyzing follow-up calls)
- Single boundary: downstream never bypasses staging

### Minimal Transformation
**What We Do:**
- Cast text → timestamp (`change_time::timestamp`, `due_to::timestamp`)
- Cast text → boolean (`done::boolean`)
- Rename ambiguous columns (`type → activity_type`)

**What We DON'T Do:**
- Filter rows (business scope belongs in intermediate)
- Compute derived columns (event_month computed where used, not here)
- Cast polymorphic columns (new_value stays text until intermediate)

### ✅ Pass-Through Where Appropriate
**Models:**
- `stg_stages` - pure pass-through (except defensive `stage_id::integer`)
- `stg_activity_types` - pure pass-through
- `stg_users` - pure pass-through

**Rationale:** These are small lookup tables. No transformation needed.

---

## Why Zero Tests?

**Question:** Why does `staging/schema.yml` have 0 tests?

**Answer:** `sources.yml` already tests the raw inputs:
- `not_null` on every key column
- `unique` on every primary key  
- `accepted_values` on categorical columns
- `relationships` on foreign keys
- `is_valid_timestamp` on timestamp columns

Staging models only cast these columns. If the source test passes:
- `not_null` on source → cast output is non-null
- `is_valid_timestamp` on source → `::timestamp` cast succeeds
- `unique` on source → same values, different type, still unique

**Testing the cast output would be redundant.**

---

## Column Decisions

| Proposed Rename | Reason for Rejection |
|-----------------|----------------------|
| `change_time → change_ts` | Abbreviation adds nothing, loses "time" meaning |
| `changed_field_key → field_key` | Ambiguous without "changed_" context |
| `new_value → new_value_raw` | Implies processed version exists (it doesn't) |
| `assigned_to_user → assigned_to_user_id` | Already implies user ID |
| `due_to → due_ts` | Abbreviation loses "due by" meaning |

**Rationale:** Renames should add clarity, not noise. Original names already clear.

### Renames That Were KEPT

| Rename | Reason |
|--------|--------|
| `type → activity_type` | 'type' is a reserved word and genuinely ambiguous |
| `done → is_done` | Boolean convention (is_*, has_*, can_*) |

---

## Models Not Built

### ❌ stg_fields
**Reason:** Metadata table with no concrete use case.

**What it contains:**
- `FIELD_KEY` - internal codes already validated by `accepted_values` test
- `NAME` - generic schema labels, not business labels
- `FIELD_VALUE_OPTIONS` - JSON duplicating what stages/activity_types provide

**Conclusion:** Every job it could do is already handled by tests or lookup tables.

### ✅ stg_users  
**Reason:** Business dimension (unlike fields which is metadata).

**Why built despite not being consumed:**
- 501 deals have multiple user assignments (ownership ambiguous)
- Business rule needed: latest owner? owner at time of stage change?
- Model ready when rule defined
- Signals "considered and deferred" not "forgot"

---

## Materialization

**All staging models are VIEWS.**

**Rationale:**
- Zero storage overhead
- Instant "refresh" (just re-read source)
- Source data changes rarely (append-only)
- Views appropriate for thin typing layer

**Set in dbt_project.yml:**
```yaml
staging:
  +materialized: view
  +schema: staging
```

---

## Upstream Dependencies

Staging reads directly from raw sources defined in `sources.yml`:

```
sources:
  - name: pipedrive_raw
    tables:
      - deal_changes (15,406 rows)
      - activity (4,579 rows)
      - stages (9 rows)
      - activity_types (4 rows)
      - users (1,787 rows)
```

---

## Downstream Consumers

| Staging Model | Consumed By |
|---------------|-------------|
| `stg_deal_changes` | `int_deal_stage_events` |
| `stg_activity` | `int_sales_call_events` |
| `stg_stages` | `int_deal_stage_events` |
| `stg_activity_types` | `int_sales_call_events` |
| `stg_users` | (not yet consumed) |

---

## Running This Layer

```bash
# Build all staging models
dbt run --select staging

# Test sources (staging has 0 tests)
dbt test --select source:*

# View lineage
dbt docs generate && dbt docs serve
```

---

## Key Takeaway

**Staging is a typed wrapper, nothing more.**

It establishes a clean contract boundary so intermediate never touches raw sources. All business logic (filtering, joining, deriving) happens downstream.