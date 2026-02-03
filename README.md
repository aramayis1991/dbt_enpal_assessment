# Enpal Sales Funnel Analytics - dbt Project

> **Senior BI Developer Technical Assessment**
> 
> A production-grade dbt project implementing a three-layer architecture for Pipedrive sales funnel analytics with PostgreSQL and Power BI.

---

## Project Overview

This project transforms raw Pipedrive sales data into actionable funnel metrics, enabling stakeholders to:
- Track deal progression through the sales funnel
- Identify conversion bottlenecks at each stage
- Monitor sales call effectiveness  
- Analyze month-over-month funnel performance

**Tech Stack:**
- **Transformation:** dbt Core
- **Database:** PostgreSQL
- **Visualization:** Power BI Desktop
- **Orchestration:** Docker Compose

---

## Architecture

### Three-Layer Design

```
┌─────────────────────────────────────────────────────────────────┐
│  STAGING LAYER (Views)                                          │
│  ───────────────────────                                        │
│  Purpose: Type raw data, establish contract boundary            │
│  Models: 5 views (deal_changes, activity, stages, etc.)         │
│  Tests: 0 (sources.yml already tests inputs)                    │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│  INTERMEDIATE LAYER (Incremental Tables)                        │
│  ────────────────────────────────────────                       │
│  Purpose: Event fact tables with business logic                 │
│  Models: 2 incremental tables (stage events, call events)       │
│  Tests: 16 tests (not_null, relationships, unique_combination)  │
│  Optimization: 2-day lookback, timestamp-range filtering        │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│  REPORTING LAYER (Incremental Table)                            │
│  ─────────────────────────────────────                          │
│  Purpose: Pre-aggregated metrics for dashboards                 │
│  Models: 1 incremental table (monthly funnel)                   │
│  Tests: 5 tests (not_null, unique_combination)                  │
│  Optimization: Aggregate-then-union, 1-month lookback           │
└─────────────────────────────────────────────────────────────────┘
```

### Data Lineage (dbt DAG)

Data Lineage Diagram![alt text](image.png)

*Complete data flow from raw sources through staging, intermediate, and reporting layers. Shows all model dependencies and materializations (view vs incremental).

**Key observations from the lineage:**
- 4 source tables feed into 5 staging views (stg_users not shown as it's not consumed yet)
- 2 staging views feed each intermediate model (stage events, call events)
- Both intermediate models converge into the single reporting table
- Orange arrows indicate data flow; view/incremental badges show materialization

### Key Design Principles

**Lossless Staging** - No early filtering, supports future use cases  
**Incremental Where It Matters** - Optimized for 1000x scale  
**Sargable Filters** - Timestamp-range predicates, index-friendly  
**Composite Unique Keys** - Readable, debuggable (no md5 hashes)  
**Aggregate-Then-Union** - Pushes reduction earlier for efficiency  
**DRY Macros** - Reusable incremental filters, custom tests  

---

## Quick Start

### Prerequisites

- Docker & Docker Compose
- dbt Core 1.8+ (`pip install dbt-postgres`)
- PostgreSQL 14+
- Power BI Desktop (for dashboard)

### Setup

1. **Clone and navigate to project:**
   ```bash
   cd dbt_enpal_assessment/
   ```

2. **Start PostgreSQL:**
   ```bash
   docker-compose up -d
   ```

3. **Load seed data:**
   ```bash
   dbt seed
   ```

4. **Build all models:**
   ```bash
   dbt run
   ```

5. **Run all tests:**
   ```bash
   dbt test
   ```

6. **Generate documentation:**
   ```bash
   dbt docs generate
   dbt docs serve
   ```

### Incremental Refresh

For daily/hourly runs after initial build:
```bash
dbt run --select intermediate+ reporting+
dbt test --select intermediate+ reporting+
```

This only rebuilds intermediate and reporting layers incrementally.

---

## Project Structure

```
dbt_enpal_assessment/
├── README.md                          # This file
├── dbt_project.yml                    # Project config (layer defaults)
├── profiles.yml                       # Database connection
├── packages.yml                       # Dependencies (none required)
│
├── models/
│   ├── sources.yml                    # Source definitions + 35 tests
│   │
│   ├── staging/
│   │   ├── README.md                  # Staging layer docs
│   │   ├── schema.yml                 # Model docs (0 tests)
│   │   ├── stg_deal_changes.sql       # 15k rows
│   │   ├── stg_activity.sql           # 4.6k rows (lossless)
│   │   ├── stg_stages.sql             # 9 rows
│   │   ├── stg_activity_types.sql     # 4 rows
│   │   └── stg_users.sql              # 1.8k rows
│   │
│   ├── intermediate/
│   │   ├── README.md                  # Intermediate layer docs
│   │   ├── schema.yml                 # Model docs + 16 tests
│   │   ├── int_deal_stage_events.sql  # 8.9k rows (incremental)
│   │   └── int_sales_call_events.sql  # 2.3k rows (incremental)
│   │
│   └── reporting/
│       ├── README.md                  # Reporting layer docs
│       ├── schema.yml                 # Model docs + 5 tests
│       └── rep_sales_funnel_monthly.sql  # 128 rows (incremental)
│
├── macros/
│   ├── test_is_valid_timestamp.sql              # Custom test
│   ├── test_unique_combination_of_columns.sql   # Custom test
│   ├── get_incremental_timestamp_filter.sql     # Reusable filter
│   └── get_incremental_month_filter.sql         # Reusable filter
│
└── raw_data/
    ├── deal_changes.csv               # 15,406 rows
    ├── activity.csv                   # 4,579 rows
    ├── stages.csv                     # 9 rows
    ├── activity_types.csv             # 4 rows
    ├── users.csv                      # 1,787 rows
    └── fields.csv                     # 4 rows (not used)
```

---

## 📊 Output for Power BI

### Primary Table: `reporting.rep_sales_funnel_monthly`

**Columns:**
- `month` (DATE) - First day of month
- `funnel_step` (TEXT) - Step ID: 1-9, 2.1, 3.1
- `kpi_name` (TEXT) - Human-readable label
- `deals_count` (INTEGER) - Distinct deals at this step

**Sample Data:**
```
month       | funnel_step | kpi_name                     | deals_count
------------|-------------|------------------------------|------------
2024-01-01  | 1           | Lead Generation              | 30
2024-01-01  | 2           | Qualified Lead               | 6
2024-01-01  | 2.1         | Sales Call 1                 | 148
2024-01-01  | 3.1         | Sales Call 2                 | 139
```

### Dashboard Documentation
- **[Power BI Dashboard Documentation](PowerBI/POWER_BI_DASHBOARD.md)** - Complete guide with screenshots
- **Dashboard File:** `Sales_Funnel_Dashboard_Enpal.pbix`
- **Pages:** 3 (Executive Overview, Funnel Deep Dive, Operational Insights)
- **DAX Measures:** 17 custom measures
- **Features:** Interactive filtering, conditional formatting, month slicer, cross-page navigation

---


## Performance at Scale

### Optimizations Applied
1. Incremental materialization with smart lookback buffers
2. Timestamp-range filtering (sargable, index-friendly)
3. Aggregate-then-union pattern in reporting
4. Views for staging (zero storage overhead)

See full [performance analysis](README.md#performance-at-scale) in main README.

---

## Key Decisions

- **Lossless Staging:** `stg_activity` passes all activity types, not just sales calls
- **Incremental on Intermediate:** Earns complexity at 1000x scale
- **Composite Keys:** Readable `[deal_id, event_ts]` vs opaque md5 hashes
- **No stg_fields:** Metadata table with no concrete use case
- **Yes stg_users:** Business dimension ready for future rep attribution

---

## 📚 Documentation

- [Staging Layer README](models/staging/README.md)
- [Intermediate Layer README](models/intermediate/README.md)
- [Reporting Layer README](models/reporting/README.md)

Generate interactive docs:
```bash
dbt docs generate && dbt docs serve
```