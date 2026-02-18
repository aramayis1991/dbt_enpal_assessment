# Enpal Analytics Engineering Assessment -- dbt Project

## Overview
This project implements a scalable dbt data model to analyze Pipedrive CRM data and generate a monthly sales funnel report. The objective is to track how many deals entered each funnel step over time, including both stage transitions and key sales activities such as Sales Call 1 and Sales Call 2.

The final reporting model is:
**rep_sales_funnel_monthly**

Columns: 
- month -- Month of funnel entry 
- kpi_name -- KPI category ("Sales Funnel") 
- funnel_step -- Funnel step label 
- deals_count -- Number of deals entering the funnel step

------------------------------------------------------------------------

## Data Sources

The following Pipedrive CRM source tables were used:

----------------------------------------------------------------------------------------
Table                  Description
---------------------- -----------------------------------------------------------------
deal_changes           Tracks field changes for deals, including stage transitions
stages                 Maps stage_id to stage_name
activity               Stores deal-related activities
activity_types         Defines activity metadata including Sales Call 1 and Sales Call 2
users                  User metadata
fields                 Field metadata

-----------------------------------------------------------------------
Sources were defined using dbt's source configuration.
-----------------------------------------------------------------------

## Project Architecture

This project follows a layered dbt architecture: Sources → Staging → Intermediate → Mart
This ensures modular, reusable, and scalable data transformations.

------------------------------------------------------------------------

## Staging Layer
The staging layer normalizes raw source data by enforcing consistent data types, removing invalid records, and establishing a reliable foundation for downstream intermediate funnel models.

### stg_deal_changes
Extracts stage change events and converts stage_id to numeric format.

### stg_stages
Provides stage_id to stage_name mapping.

### stg_activity
Extracts activity events and completion status.

### stg_activity_types
Maps activity_type_key to activity_type_name, enabling identification of Sales Call events.

------------------------------------------------------------------------

## Intermediate Layer

### int_deal_stage_events
Identifies when a deal entered each stage using: min(change_time) This ensures deals are counted once per stage entry.

### int_sales_calls

Identifies "Sales Call 1" and "Sales Call 2" using activity metadata.
Filters: 
- activity_type_name IN ('Sales Call 1','Sales Call 2') 
- is_done = true 
- is_active = true

Ensures accurate identification and prevents duplicates.

### stage_funnel_mapping (Seed)

Defines funnel steps and ordering.

Contains: 
- stage_id 
- funnel_step_num 
- funnel_step
- kpi_name 
- step_order
Provides scalable funnel configuration.

### int_deal_funnel_events

Combines stage events and sales call events  into a unified funnel event dataset.
------------------------------------------------------------------------

## Mart Layer

### rep_sales_funnel_monthly

Final reporting model.
Calculates: count(distinct deal_id) 
Grouped by: 
- month 
- kpi_name 
- funnel_step
Order by :
- month 
- min(step_order) : Used to arrange correct order on step 1,2,2.1,3,3.1...,9

------------------------------------------------------------------------

## How to Run

Run the following commands:
dbt seed --full-refresh 
dbt run

Validate output:
select * from rep_sales_funnel_monthly;

------------------------------------------------------------------------

## Conclusion

This project implements a production-ready dbt pipeline to track funnel progression using CRM data. It follows analytics engineering best practices and provides a scalable and maintainable architecture suitable for reporting and further analytics.
