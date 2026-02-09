# Enapl Analytics Engineering Case Study – Approach Overview

## Goal
The objective of this case study is to design a **robust, scalable analytics data model** that supports reliable BI reporting and self-service analytics, while remaining easy to extend as business requirements evolve (e.g. new funnel steps, new activities, new KPIs).

The solution follows a **layered modeling approach** aligned with modern Analytics Engineering best practices and BI-first thinking.

---

## High-Level Architecture

The warehouse is structured into **four logical layers**:

1. **Raw**
2. **Base**
3. **Publication (Facts & Dimensions)**
4. **Reporting (BI-facing models)**

Each layer has a clear responsibility, enabling separation of concerns, performance at scale, and safe iteration.

---

## 1. Raw Layer – Source-aligned & Event-complete

**Purpose**
- Ingest source data with minimal transformation
- Preserve full event history (e.g. all deal stage changes)
- Handle deduplication, incremental loading, and soft deletes

**Key Principles**
- No business logic
- No aggregation
- Data remains auditable and traceable to source systems

**Why this matters**
Funnel and lifecycle analysis depends on **event completeness**. By avoiding aggressive deduplication at this stage, all downstream funnel events (e.g. multiple stage transitions per deal) remain available.

**Materialization**
- `incremental` for event-heavy tables  
- Optimized for efficient reprocessing without data loss

---

## 2. Base Layer – Business-cleaned & Stable

**Purpose**
- Standardize schemas, data types, and naming
- Apply lightweight business rules that may evolve over time
- Provide a stable contract for downstream models

**Typical Logic**
- Type casting and normalization
- Boolean standardization
- Timestamp consistency
- Basic enrichment without changing grain

**Why this matters**
This layer prevents duplication of logic across facts and dimensions and keeps downstream models simple and consistent.

**Materialization**
- `view`
- Designed for flexibility and fast iteration

---

## 3. Publication Layer – Analytics-ready Star Schema

**Purpose**
- Expose clean **fact and dimension tables** for analytics and BI
- Enforce clear grains and referential integrity
- Optimize for query performance and reuse

### Dimensions
- Contain descriptive attributes and business semantics  
- Centralize funnel definitions (e.g. funnel step, ordering)

### Facts
- Represent atomic business events (e.g. stage changes, activities)
- Contain foreign keys only — no duplicated descriptive fields

**Why this matters**
This structure enables:
- Consistent metrics across dashboards
- Easy extensibility (new facts or dimensions)
- BI-friendly joins and performance

**Materialization**
- `table`
- Optimized for frequent BI queries

---

## 4. Reporting Layer – BI-facing & KPI-focused

**Purpose**
- Serve as the final consumption layer for dashboards
- Contain aggregations only (no business logic)
- Align outputs directly with business questions

**Example**
- Monthly sales funnel reporting combining:
  - Deal stage transitions
  - Activity-based funnel steps (e.g. Sales Calls)

**Why this matters**
BI teams can self-serve from reporting models without needing to understand upstream complexity, while changes to funnel logic remain centralized and reusable.

**Materialization**
- `table` (or `view` depending on performance needs)

---

## Why This Approach Works in Practice

- **Scalable**: Handles growing data volumes and new use cases
- **Maintainable**: Clear ownership of logic by layer
- **BI-first**: Optimized for analyst and stakeholder consumption
- **Extensible**: New funnel steps or KPIs can be added without rewrites
- **Production-ready**: Mirrors patterns used in mature analytics teams

---

## Summary
This approach delivers a **practical, future-proof analytics foundation** that balances correctness, performance, and flexibility.  
It supports today’s reporting needs while remaining adaptable to Enpal’s evolving business and analytics maturity.