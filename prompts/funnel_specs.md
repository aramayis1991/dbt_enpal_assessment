# Sales Funnel Reporting Model Specification

## Target Model
- **Model Name**: `rep_sales_funnel_monthly`
- **Granularity**: Monthly intervals (per funnel step)
- **Objective**: Show how many clients entered each funnel step in a given month.

## Schema / Columns
The reporting model must contain the following columns exactly:
- `month`: The month of the activity.
- `kpi_name`: The name of the KPI / step.
- `funnel_step`: The number/identifier of the funnel step.
- `deals_count`: The count of deals/clients that entered the step during that month.

## Funnel Steps / KPIs
The reporting model needs to incorporate the following funnel steps in order:

| Step | KPI Name | Description |
|---|---|---|
| **Step 1** | Lead Generation | Client first generated as a lead |
| **Step 2** | Qualified Lead | Lead is qualified |
| *Step 2.1* | Sales Call 1 | Sub-step under Qualified Lead |
| **Step 3** | Needs Assessment | Assessing the client's needs |
| *Step 3.1* | Sales Call 2 | Sub-step under Needs Assessment |
| **Step 4** | Proposal/Quote Preparation | Building proposals/quotes |
| **Step 5** | Negotiation | Negotiating terms |
| **Step 6** | Closing | Finalizing the deal |
| **Step 7** | Implementation/Onboarding | Client onboarding and setup |
| **Step 8** | Follow-up/Customer Success | Ongoing customer success touchpoints |
| **Step 9** | Renewal/Expansion | Contract renewal or account expansion |

---

## Architectural Considerations

> [!IMPORTANT]
> **Data Layer Reusability**
> Do not build a single monolithic query that satisfies only this report. The intermediate models (staging, intermediate layers) must structure the source Pipedrive CRM data cleanly so they can support other requests and KPIs in the future.
