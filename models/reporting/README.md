# Reporting Layer

> **Purpose:** Pre-aggregated metrics for dashboards. Power BI reads directly from here.

---

## Model (1)

| Model | Rows | Grain | Unique Key |
|-------|------|-------|------------|
| `rep_sales_funnel_monthly` | 128 | One row per (month, funnel_step) | `[month, funnel_step]` |

**Incremental table** with `delete+insert` strategy and 1-month lookback.

---

## What This Model Does

### Input: Two Event Fact Tables

```
int_deal_stage_events (8,906 rows)
  ↓ Aggregate by month + funnel_step
  ↓ Result: ~100 rows

int_sales_call_events (2,269 rows)
  ↓ Aggregate by month + funnel_step  
  ↓ Result: ~28 rows

UNION ALL → 128 rows
```

### Output: Monthly Funnel Metrics

```sql
SELECT
  month,        -- 2024-01-01, 2024-02-01, ...
  funnel_step,  -- '1', '2', '2.1', '3', '3.1', ..., '9'
  kpi_name,     -- 'Lead Generation', 'Sales Call 1', ...
  deals_count   -- COUNT(DISTINCT deal_id)
```

---


## Incremental Strategy

### Configuration (in `schema.yml`)

```yaml
config:
  unique_key: [month, funnel_step]
  incremental_strategy: delete+insert
  on_schema_change: sync_all_columns
```

### How It Works

**First run:**
```sql
-- Aggregate all months from intermediate
SELECT event_month, funnel_step, kpi_name, COUNT(DISTINCT deal_id)
FROM int_deal_stage_events
GROUP BY ...
-- Result: ~100 rows
```

**Subsequent runs:**
```sql
-- Only aggregate recent months
SELECT event_month, funnel_step, kpi_name, COUNT(DISTINCT deal_id)
FROM int_deal_stage_events
WHERE event_month >= (
    SELECT coalesce(max(month), current_date - interval '1 month')
    FROM {{ this }}
) - interval '1 month'
GROUP BY ...
-- Result: ~16 rows (2 months × 8 steps average)
```

**What happens:**
1. **DELETE:** Rows where `(month, funnel_step)` match the incoming batch
2. **INSERT:** Fresh aggregates for those same months/steps
3. **Result:** Latest counts for recent months, old months untouched

### Why 1-Month Lookback?

**Purpose:** Recalculate current month + 1 previous month.

**Scenario:** Late-arriving stage events land in an already-closed month. The 1-month buffer means next run will recalculate that month's totals.

**Why not 2 months?**
- Current month is always open (new events daily)
- Previous month catches late arrivals
- 2 months = reprocessing unnecessarily old closed months

---

## Month vs Timestamp Filtering

### Why Filter on event_month, Not event_ts?

**Correct (what we do):**
```sql
WHERE event_month >= (SELECT max(month) FROM {{ this }}) - interval '1 month'
```

**Incorrect (mixing semantics):**
```sql
WHERE event_ts >= (SELECT max(month) FROM {{ this }}) - interval '1 month'
```

**Why it matters:**
- `event_month` is already month-truncated (2024-03-01 00:00:00)
- Comparing month-to-month is semantically clear
- Comparing timestamp-to-month is confusing (apples vs oranges)

---

## Output Contract (for Power BI)

### Columns

| Column | Type | Description | Example |
|--------|------|-------------|---------|
| `month` | DATE | First day of month | 2024-01-01 |
| `funnel_step` | TEXT | Step ID (1-9, 2.1, 3.1) | '2.1' |
| `kpi_name` | TEXT | Human-readable label | 'Sales Call 1' |
| `deals_count` | INTEGER | Distinct deals at this step | 148 |

### Sample Data

```
month       | funnel_step | kpi_name                     | deals_count
------------|-------------|------------------------------|------------
2024-01-01  | 1           | Lead Generation              | 30
2024-01-01  | 2           | Qualified Lead               | 6
2024-01-01  | 2.1         | Sales Call 1                 | 148
2024-01-01  | 3           | Needs Assessment             | 0
2024-01-01  | 3.1         | Sales Call 2                 | 139
2024-01-01  | 4           | Proposal/Quote Preparation   | 1
...
```

### Data Range

- **Months:** Jan 2024 → Feb 2025 (14 months)
- **Funnel Steps:** 11 unique (1, 2, 2.1, 3, 3.1, 4, 5, 6, 7, 8, 9)
- **Total Rows:** 128 (not all months have all steps)

---

## Power BI Integration

### 1. Connect to Data

**In Power BI Desktop:**
- Get Data → PostgreSQL
- Server: `localhost` (or your server)
- Database: `enpal_assessment`
- Table: `reporting.rep_sales_funnel_monthly`

### 2. Create Dimension Tables (in Power BI)

**DimDate:**
```dax
DimDate = 
VAR MinDate = MIN(rep_sales_funnel_monthly[month])
VAR MaxDate = MAX(rep_sales_funnel_monthly[month])
RETURN
CALENDAR(MinDate, MaxDate)
```

**DimFunnelStep:**
```dax
DimFunnelStep = 
DATATABLE(
    "StepID", STRING,
    "StepName", STRING,
    "SortOrder", INTEGER,
    {
        {"1", "Lead Generation", 1},
        {"2", "Qualified Lead", 2},
        {"2.1", "Sales Call 1", 3},
        {"3", "Needs Assessment", 4},
        {"3.1", "Sales Call 2", 5},
        ...
    }
)
```

### 3. Create Relationships

- `rep_sales_funnel_monthly[month]` → `DimDate[Date]` (many-to-one)
- `rep_sales_funnel_monthly[funnel_step]` → `DimFunnelStep[StepID]` (many-to-one)

### 4. Key DAX Measures

```dax
TotalDeals = SUM(rep_sales_funnel_monthly[deals_count])

ConversionRate = 
DIVIDE(
    CALCULATE([TotalDeals], kpi_name = "Closing"),
    CALCULATE([TotalDeals], kpi_name = "Lead Generation"),
    0
)

MoMGrowth = 
VAR CurrentMonth = CALCULATE([TotalDeals], month = MAX(month))
VAR PreviousMonth = CALCULATE([TotalDeals], month = EDATE(MAX(month), -1))
RETURN DIVIDE(CurrentMonth - PreviousMonth, PreviousMonth, 0)
```

See [Power BI Dashboard Guide](../../docs/power_bi_setup.md) for full DAX library.

---

## Testing

### Tests in `schema.yml` (5 total)

**not_null** - All output columns (4 tests)
- `month`, `funnel_step`, `kpi_name`, `deals_count`

**unique_combination_of_columns** - Grain (1 test)
- `[month, funnel_step]` must be unique

---

## Performance at Scale

### Current Scale
- **Rows:** 128
- **Run time:** < 0.1 seconds (full refresh)
- **Incremental:** < 0.05 seconds (processes ~16 rows)

### At 1000x Scale
- **Rows:** ~12,800 (14 months × 11 steps × ~85 coverage)
- **Full refresh:** ~10 seconds (aggregate 11M events)
- **Incremental (1-month):** ~1 second (aggregate ~180k recent events)
- **Speedup:** 10x faster

---

## Macros Used

### `get_incremental_month_filter(column, months)`

**Purpose:** DRY incremental filter for month-based aggregates

**Usage:**
```sql
{% if is_incremental() %}
WHERE {{ get_incremental_month_filter('event_month', 1) }}
{% endif %}
```

**Expands to:**
```sql
event_month >= (
    SELECT coalesce(max(month), date_trunc('month', current_date))
    FROM {{ this }}
) - interval '1 month'
```

---

## Upstream Dependencies

| This Model | Reads From |
|------------|------------|
| `rep_sales_funnel_monthly` | `int_deal_stage_events`, `int_sales_call_events` |

---

## Downstream Consumers

| This Model | Consumed By |
|------------|-------------|
| `rep_sales_funnel_monthly` | Power BI Dashboard |

---

## Running This Layer

```bash
# Build reporting model
dbt run --select reporting

# Incremental refresh only
dbt run --select reporting

# Full refresh (rebuild from scratch)
dbt run --select reporting --full-refresh

# Run tests
dbt test --select reporting
```

---

## Key Takeaway

**Reporting is the dashboard's direct data source.**

It pre-aggregates intermediate event tables by month and funnel step, producing a small (128-row) table that Power BI can query instantly. The aggregate-then-union pattern and 1-month incremental strategy keep it efficient at scale.