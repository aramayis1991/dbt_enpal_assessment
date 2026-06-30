# Metrify Data Engineering Lead - Interview Context

This document compiles the context and insights gained from both the Talent Acquisition (TA) screening and the Hiring Manager (HM) interviews.

---

## 1. Role & Expectations

- **Title Context**: Originally written as *Data Engineering Lead*, but also discussed as *Analytics Engineer Lead* because of their immediate team needs.
- **Nature of the Role**: A hands-on **player-coach** (lead) role rather than a pure people manager.
- **Primary Objective**: **Centralize chaos and bring structure, order, and coordination** to a flat, decentralized environment. Mentoring is not the main focus since the team already works relatively independently, but they lack supervision, clear ownership, and standard practices.
- **Reporting Structure**: Intentionally low-hierarchy. Currently, reporting is fuzzy (people report to the PM, EM, or CTO). The goal is to establish clear ownership and reduce the "everyone reporting to everyone" dynamic.
- **Work Model**: Hybrid setup, with the team typically in the Berlin campus office 3–4 days a week.

---

## 2. Team Structure (Metrify)

Metrify is a small but growing team of about **4 data people**:
- **1 Data Engineer** (junior, around 1 year of experience, highly motivated and curious but needs guidance).
- **2 Analytics Engineers**.
- **1 Technical Product Manager (PM)** (assisting with project guidance).

---

## 3. Key Pain Points & Recent Interventions

- **Communication Bottlenecks**: Previously, cross-team requests (specifically from the central Energy team needing Metrify's data) were blocked by a single point of failure (one person handling communication poorly, missing deadlines, and failing to raise blockers).
- **Process Gaps**: A lack of ticketing discipline and project management structure.
- **Recent Support**: Daria and a data engineer from the central Energy team stepped in to help Metrify build basic workflows:
  - Guided them to use **Azure Boards** for Kanban.
  - Implemented **weekly syncs/connects** within the data team.
  - Built an automated Slack/Teams channel integration to auto-create tickets from requests.

---

## 4. Technical Domain & Stack

- **Domain**: Metrify manages **smart meter readings** and customer-level 15-minute electricity consumption data in production.
- **Stack**: dbt (Data Build Tool), Airflow, Tableau, Postgres (local development via Docker).
- **Future Vision**: Building stable semantic/thematic layers in BI rather than ad-hoc dashboards, and leveraging AI tools to increase user productivity.
