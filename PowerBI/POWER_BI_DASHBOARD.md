# Power BI Dashboard Documentation

> **Sales Funnel Analytics Dashboard**  
> File: `Sales_Funnel_Dashboard_Enpal.pbix`    
> Created: February 2026  
> Purpose: Senior BI Developer Assessment Submission

---

## Dashboard Overview

An interactive three-page Power BI dashboard providing comprehensive analytics for the Pipedrive sales funnel. Built on top of the dbt transformation layer, this dashboard enables stakeholders to:

- **Monitor** funnel performance and conversion rates in real-time
- **Identify** bottlenecks and drop-off points at each stage
- **Track** month-over-month trends and growth patterns
- **Analyze** stage-specific performance metrics
- **Make** data-driven decisions on sales process optimization

**Target Audience:** Sales Leadership, Revenue Operations, Executive Management, Sales Ops Analysts

**Data Refresh:** Connects directly to PostgreSQL `reporting.rep_sales_funnel_monthly` table (incremental refresh recommended: daily)

---

## Data Model

**Star Schema Design:**

```
┌──────────────────┐
│    DimDate       │
│  (Calendar)      │
│  - Date          │
│  - MonthYear     │◄──────┐
│  - Quarter       │       │
└──────────────────┘       │
                           │
┌──────────────────────────┴───────────────────────┐
│   rep_sales_funnel_monthly (Fact Table)          │
│   - month (PK)                                   │
│   - funnel_step (PK)                             │
│   - kpi_name                                     │
│   - deals_count                                  │
└──────────────────────────┬───────────────────────┘
                           │
                           │
┌──────────────────────────▼───┐
│    DimFunnelStep             │
│  (Stage Lookup)              │
│  - StepID (PK)               │
│  - StepName                  │
│  - SortOrder                 │
│  - StageType                 │
└──────────────────────────────┘
```

### Fact Table: `reporting.rep_sales_funnel_monthly`

- **Grain:** One row per (month, funnel_step) combination
- **Columns:**
  - `month` (DATE) - First day of month
  - `funnel_step` (TEXT) - Step ID: '1', '2', '2.1', '3', '3.1', ..., '9'
  - `kpi_name` (TEXT) - Human-readable stage label
  - `deals_count` (INTEGER) - Count of distinct deals at this stage
- **Rows:** 128 (14 months × average 9 stages per month)
- **Date Range:** January 2024 - February 2025
- **Source:** Aggregated from intermediate layer via dbt

### Dimension Tables

#### DimDate (Calendar Table)
- **Created in:** Power BI (DAX)
- **Columns:** Date, Year, MonthName, MonthYear, Quarter
- **Range:** Dynamic (min/max from fact table)
- **Purpose:** Time intelligence, month slicer

#### DimFunnelStep (Stage Lookup)
- **Created in:** Power BI (DAX DATATABLE)
- **Columns:** StepID, StepName, SortOrder, StageType
- **Rows:** 11 (9 stages + 2 activities)
- **Purpose:** Ensure correct funnel ordering, distinguish stages vs activities

**Stage Mapping:**
| StepID | StepName | SortOrder | StageType |
|--------|----------|-----------|-----------|
| 1 | Lead Generation | 1 | Stage |
| 2 | Qualified Lead | 2 | Stage |
| 2.1 | Sales Call 1 | 3 | Activity |
| 3 | Needs Assessment | 4 | Stage |
| 3.1 | Sales Call 2 | 5 | Activity |
| 4 | Proposal/Quote Preparation | 6 | Stage |
| 5 | Negotiation | 7 | Stage |
| 6 | Closing | 8 | Stage |
| 7 | Implementation/Onboarding | 9 | Stage |
| 8 | Follow-up/Customer Success | 10 | Stage |
| 9 | Renewal/Expansion | 11 | Stage |

### Relationships

```
rep_sales_funnel_monthly[month] → DimDate[Date] (Many-to-One)
rep_sales_funnel_monthly[funnel_step] → DimFunnelStep[StepID] (Many-to-One)
```

Both relationships:
- Cardinality: Many-to-One (*:1)
- Cross filter direction: Single
- Active: Yes

---

## 📄 Dashboard Pages

### Page 1: Executive Overview

**Purpose:** High-level funnel performance snapshot for executives

**Target Audience:** C-suite, VP Sales, Senior Leadership

**Key Question:** "How is the funnel performing overall?"

![Page 1 - Executive Overview](page1_executive_overview.png)

#### Visuals:

1. **KPI Card: Total Deals in Funnel**
   - Measure: `TotalDealsThisMonth`
   - Shows: Total distinct deals across all stages in selected month
   - Example: **5** deals (Feb 2025 with all stages selected)

2. **KPI Card: Lead → Closing Conversion**
   - Measure: `ConversionRate`
   - Shows: % of leads that reach closing stage
   - Conditional formatting:
     - Green background (≥20%): High conversion
     - Yellow background (10-20%): Moderate conversion
     - Red background (<10%): Low conversion
   - Example: **37%** (green - healthy conversion)

3. **KPI Card: Month-over-Month Growth**
   - Measure: `MoMGrowth`
   - Shows: % change vs previous month
   - Conditional formatting (text color):
     - Green (>0%): Growth
     - Red (<0%): Decline
     - Gray (=0%): Flat
   - Example: **-89.4%** (red - significant decline)

4. **Funnel Chart: Current Month Deal Flow**
   - Category: `DimFunnelStep[StepName]`
   - Values: `TotalDeals`
   - Shows: Classic funnel visualization with deal counts at each stage
   - Purpose: Visual representation of pipeline narrowing

5. **Stacked Area Chart: Funnel Evolution Over Time**
   - X-axis: `month`
   - Y-axis: `TotalDeals`
   - Legend: `DimFunnelStep[StepName]`
   - Shows: All 14 months stacked by stage
   - Purpose: Identify trends, seasonality, stage performance over time

#### Insights from Page 1:
- Pipeline peaked in Jul-Aug 2024 (~1,500 total deals)
- Significant decline in Feb 2025 (only 5 deals shown when filtered)
- Conversion rate of 37% is healthy (above 20% threshold)
- Sharp MoM decline indicates need for investigation

---

### Page 2: Funnel Deep Dive

**Purpose:** Detailed conversion analysis and bottleneck identification

**Target Audience:** Sales Ops, Revenue Operations, Sales Managers

**Key Question:** "Where are deals getting stuck and why?"

![Page 2 - Funnel Deep Dive](page2_funnel_deep_dive.png)

#### Visuals:

1. **Gauge: Sales Call Effectiveness**
   - Measure: `CallConversionRate`
   - Shows: % of deals progressing from Sales Call 1 → Sales Call 2
   - Value: **98.2%** (exceeds 70% target - excellent)
   - Target line: 70%
   - Color bands: Red (0-50%), Yellow (50-70%), Green (70-100%)
   - Purpose: Evaluate if sales calls are effective at advancing deals

2. **Table: Stage-by-Stage Conversion**
   - Columns:
     - `StepName`
     - `CurrentStageDeals` - Deals at current stage
     - `NextStageDeals` - Deals at next stage
     - `ConversionPct` - Progression rate
   - Key insights:
     - Sales Call 1 shows 114.2% conversion (data quality issue - deals moving backward?)
     - Follow-up/Customer Success has lowest conversion: 67.6%
     - Most stages show 75-85% progression (healthy)

3. **Bar Chart: Biggest Drop-Offs (Bottlenecks)**
   - Measure: `DealDropOff` (CurrentStage - NextStage)
   - Y-axis: Stage name
   - X-axis: Number of deals lost
   - Purpose: Prioritize where to focus improvement efforts

4. **Line Chart: Stage Trends Over Time**
   - X-axis: Month
   - Y-axis: `TotalDeals`
   - Lines: One per stage (colored by stage)
   - Purpose: How each individual stage evolves month-by-month

#### Insights from Page 2:
- Top of funnel (lead gen → qualified) is the biggest bottleneck
- Sales call effectiveness is excellent (98% progression)
- Conversion rates > 100% indicate data quality issues (deals moving backward in funnel)
- Systemic decline affects all stages uniformly (suggests market factors, not process issues)

---

### Page 3: Operational Insights

**Purpose:** Performance trends and health metrics for operational planning

**Target Audience:** Revenue Operations, Data Analysts, Operations Managers

**Key Question:** "What are the underlying trends and how healthy is the funnel?"

![Page 3 - Operational Insights](page3_operational_insights.png)

#### Visuals:

1. **KPI Card: Total Pipeline**
   - Measure: `TotalDeals` (all months)
   - Purpose: Overall pipeline size context

2. **KPI Card: Avg Deals/Month**
   - Measure: `AvgDealsPerMonth`
   - Purpose: Baseline performance metric

3. **KPI Card: Funnel Health Score**
   - Measure: `FunnelHealthScore` (weighted conversion metric)


4. **KPI Card: Year-over-Year Growth**
   - Measure: `YoYGrowth`
   - Purpose: Long-term trend indicator

5. **Line Chart: Deals Trend with 3-Month Moving Average**
   - Measures:
     - `TotalDeals` (blue solid line) - Actual monthly deals
     - `ThreeMonthMA` (orange dashed line) - Smoothed trend
   - Purpose: Remove short-term volatility, see underlying trend

6. **Matrix Heatmap: Stage Performance by Month**
   - Rows: `StepName`
   - Values: `TotalDeals`
   - Key insights:
     - Aug 2024 was peak month (darkest blues) across most stages
     - Dec 2024 and Feb 2025 show very low activity (light colors)
     - Lead Generation consistently has highest volume

7. **Bar Chart: Top Performing Stages**
   - Y-axis: Stage name
   - X-axis: `TotalDeals`
   - Shows: Lead Generation dominates (2000 deals), then Qualified Lead (1483)
   - Purpose: Identify which stages have most activity

#### Insights from Page 3:
- Strong seasonal pattern: peak in mid-2024, sharp decline in late 2024/early 2025
- Moving average confirms real trend, not statistical noise
- YoY decline of -99.44% is extreme - warrants investigation
- Avg 798 deals/month provides baseline for forecasting
- Funnel health score formula needs refinement (shouldn't exceed 100)

---


## 🔧 Technical Configuration

### Data Source Connection

**Connection Type:** PostgreSQL  
**Server:** localhost (or your production server)  
**Database:** enpal_assessment  
**Schema:** reporting  
**Table:** rep_sales_funnel_monthly  

**Connection String Example:**
```
Server=localhost;Database=enpal_assessment;
```

**Authentication:**
- Username: postgres (or your database user)
- Password: (stored in Power BI credential manager)

### Refresh Settings

**Scheduled Refresh (Power BI Service):**
- Frequency: Daily (recommended)
- On failure: Email alert to BI team

### Performance Optimization

**Optimization Techniques Applied:**
- Star schema (no snowflaking)
- Pre-aggregated source (monthly grain, not daily)
- Minimal calculated columns (most logic in measures)
- Proper data types (DATE for dates, INTEGER for counts)

### DAX Measures Inventory

**Total Measures Created:** 17

**Organized by Category:**

**Base Measures (3):**
- TotalDeals
- TotalDealsThisMonth
- TotalDealsPrevMonth

**Funnel Metrics (2):**
- LeadGenDeals
- ClosingDeals

**Call Metrics (2):**
- Call1Deals
- Call2Deals

**KPI Measures (2):**
- ConversionRate
- MoMGrowth

**Advanced Metrics (4):**
- YoYGrowth
- ThreeMonthMA
- AvgDealsPerMonth
- FunnelHealthScore

**Supporting Measures (4):**
- LatestMonth
- IsLatestMonth
- CallConversionRate
- DealDropOff

---

## 🎓 Key Takeaways

**What This Dashboard Demonstrates:**

**Data Modeling Expertise**
- Proper star schema design
- Clean relationships between fact and dimensions
- Performance-optimized structure

**DAX Proficiency**
- 17 custom measures from simple to complex
- Time intelligence (MoM, YoY, moving averages)
- Conditional logic and error handling

**Business Understanding**
- Conversion rates matter more than volume
- Bottleneck identification drives action
- Multiple analysis perspectives (executive, operational, analytical)


