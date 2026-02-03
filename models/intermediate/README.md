# Intermediate Layer

> **Purpose:** Event fact tables with business logic. Filter, join, derive.

---

## Models (2)

| Model | Grain | Unique Key |
|-------|-------|------------|
| `int_deal_stage_events` | One row per deal per stage change | `[deal_id, event_ts]` |
| `int_sales_call_events` | One row per deal per sales call | `[deal_id, event_ts, funnel_step]` |

**Both are incremental tables** with `delete+insert` strategy and 2-day lookback.

---

## What This Layer Does

### 1. **Filters** (Business Scope)

**int_deal_stage_events:**
```sql
WHERE changed_field_key = 'stage_id'
```
Cuts from 15,406 to 8,906 rows. Only stage change events matter for the funnel.

**int_sales_call_events:**
```sql
WHERE activity_type IN ('meeting', 'sc_2')
```
Cuts from 4,579 to 2,269 rows. Only sales calls map to funnel sub-steps.

**Why not in staging?**
- Staging is lossless (all event types pass through)
- Filtering is business logic (belongs here)
- Future use case: analyze follow-up calls without rebuilding staging

### 2. **Joins** (Enrich with Context)

**int_deal_stage_events:**
```sql
INNER JOIN stg_stages ON stage_id = s.stage_id
```
Resolves stage number → human-readable name ("Lead Generation", "Closing", etc.)

**int_sales_call_events:**
```sql
INNER JOIN stg_activity_types ON activity_type = at.type
```
Resolves type code → friendly label ("Sales Call 1", "Sales Call 2")

### 3. **Derives** (Computed Columns)

**Both models compute:**
- `event_month = date_trunc('month', event_ts)` - For reporting's GROUP BY
- `funnel_step` - Where this event sits in the funnel (1-9, or 2.1/3.1 for calls)

**Why not in staging?**
- Staging computes nothing derived
- `event_month` used by exactly one model (this one)
- Belongs where used, not one layer up

---

## Incremental Strategy

### Configuration (in `schema.yml`)

```yaml
config:
  unique_key: [deal_id, event_ts]  # or [deal_id, event_ts, funnel_step] for calls
  incremental_strategy: delete+insert
  on_schema_change: sync_all_columns
```

### How It Works

**First run:**
```sql
SELECT ... FROM stg_deal_changes
WHERE changed_field_key = 'stage_id'
-- No incremental filter, full load (8,906 rows)
```

**Subsequent runs:**
```sql
SELECT ... FROM stg_deal_changes  
WHERE changed_field_key = 'stage_id'
  AND change_time >= (
      SELECT coalesce(max(event_ts), '1970-01-01'::timestamp)
      FROM {{ this }}
  ) - interval '2 days'
-- Only process events from last 2 days
```

**What happens:**
1. **DELETE:** Rows where `(deal_id, event_ts)` match the incoming batch
2. **INSERT:** Fresh rows for those same keys
3. **Result:** Latest data for recent events, old data untouched

### Why 2-Day Lookback?

**Purpose:** Catch late-arriving events.

**Scenario:** A deal changed stage on Monday, but the event didn't land in the warehouse until Wednesday. The 2-day buffer means Wednesday's run will reprocess Monday's events.

**Why not 30 days?**
- 30-day buffer = reprocess entire month every run
- At 1000x scale: scans 750k rows instead of 600 rows
- Not a lookback buffer, a full refresh in disguise

---

## Business Logic Decisions

### Casting new_value to Integer

**Where:** Intermediate (here), not staging

**Why:**
```sql
-- In staging:
new_value  -- text (polymorphic: stage_id, user_id, timestamp, etc.)

-- In intermediate (after filter):
new_value::integer as stage_id  -- safe now, we know it's stage_id
```

Casting before filtering = crash on non-integer values (user_id events).  
Casting after filtering = safe, valid.

### Funnel Step Mapping

**int_deal_stage_events:**
```sql
new_value::text as funnel_step  -- '1', '2', '3', ... '9'
```
Stage ID is the funnel step.

**int_sales_call_events:**
```sql
CASE
  WHEN activity_type = 'meeting' THEN '2.1'
  WHEN activity_type = 'sc_2' THEN '3.1'
END as funnel_step
```
Business rule: Sales Call 1 sits between stage 2 and 3, Sales Call 2 after stage 3.

**Why text, not integer?**
- Need to represent sub-steps (2.1, 3.1)
- Text sort produces correct funnel order: 1, 2, 2.1, 3, 3.1, ..., 9
- Would break at stage 10+ (lexicographic '10' < '2'), but we have 9 stages

---

## Unique Keys

### int_deal_stage_events: `[deal_id, event_ts]`

**Why this works:**
- A deal changes stage at a specific timestamp
- No duplicates in actual data (0 violations)
- Readable: "one row per deal per timestamp"
- Debuggable: duplicate shows which deal and when

**Why not md5 hash?**
- Adds computed column (storage cost at scale)
- Black box (can't see which columns duplicated)
- Solves nothing the composite key doesn't

### int_sales_call_events: `[deal_id, event_ts, funnel_step]`

**Why add funnel_step?**
- Same deal could have Sales Call 1 (meeting) and Sales Call 2 (sc_2) at the exact same `due_to` timestamp
- Especially if timestamps are rounded to the hour
- `funnel_step` differentiates: `(123, 2024-03-15 10:00, '2.1')` vs `(123, 2024-03-15 10:00, '3.1')`

**Does this solve all duplicates?**
- Solves: different call types at same timestamp ✅
- Doesn't solve: two meetings at same timestamp (but that's a data quality issue, not a valid scenario)

---

## Testing

### Tests in `schema.yml` (16 total)

**not_null** - All output columns (12 tests)
- If a column is non-null in output, test enforces it

**relationships** - Foreign keys (1 test)
- `stage_id → stg_stages.stage_id`

**accepted_values** - Constrained columns (1 test)
- `funnel_step IN ('2.1', '3.1')` for call events

**unique_combination_of_columns** - Composite keys (2 tests)
- `[deal_id, event_ts]` for stage events
- `[deal_id, event_ts, funnel_step]` for call events

---

## Performance at Scale

### Current Scale
- **Rows:** 8,906 + 2,269 = 11,175
- **Run time:** < 1 second (full refresh)
- **Incremental:** ~0.5 seconds (processes ~50 recent rows)

### At 1000x Scale
- **Rows:** 8.9M + 2.3M = 11.2M
- **Full refresh:** ~30 seconds
- **Incremental (2-day):** ~3 seconds (processes ~600 recent rows)
- **Speedup:** 10x faster

### Optimizations Applied

1. **Incremental materialization** - Only recent data processed
2. **Timestamp-range filtering** - `event_ts >= (subquery) - interval '2 days'`
   - Sargable predicate (can use btree index on event_ts)
   - More efficient than `date_trunc(event_ts) >= ...`
3. **DRY macro** - Incremental logic in `get_incremental_timestamp_filter` macro
4. **Minimal columns** - Only output what reporting needs

---

## Macros Used

### `get_incremental_timestamp_filter(column, days)`

**Purpose:** DRY incremental filter for timestamp-based models

**Usage:**
```sql
{% if is_incremental() %}
  AND {{ get_incremental_timestamp_filter('dc.change_time', 2) }}
{% endif %}
```

**Expands to:**
```sql
dc.change_time >= (
    SELECT coalesce(max(event_ts), '1970-01-01'::timestamp)
    FROM {{ this }}
) - interval '2 day'
```

**Benefits:**
- Logic defined once, used twice
- Change lookback period in one place
- Consistent pattern across both intermediate models

---

## Upstream Dependencies

| Model | Reads From |
|-------|------------|
| `int_deal_stage_events` | `stg_deal_changes`, `stg_stages` |
| `int_sales_call_events` | `stg_activity`, `stg_activity_types` |

---

## Downstream Consumers

| Model | Consumed By |
|-------|-------------|
| `int_deal_stage_events` | `rep_sales_funnel_monthly` |
| `int_sales_call_events` | `rep_sales_funnel_monthly` |

---

## Running This Layer

```bash
# Build all intermediate models
dbt run --select intermediate

# Incremental refresh only
dbt run --select intermediate

# Full refresh (rebuild from scratch)
dbt run --select intermediate --full-refresh

# Run tests
dbt test --select intermediate
```

---

## Key Takeaway

**Intermediate is where business logic lives.**

It filters to relevant rows, joins to add context, derives computed columns, and produces clean event fact tables that reporting can aggregate without additional transformation.