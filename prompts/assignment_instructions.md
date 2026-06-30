# Senior Analytics Engineer Take-Home Assessment

## Overview
This take-home assessment evaluates your skills and approach to analytics engineering for the Senior Analytics Engineer role at Enpal.

The assessment is structured around evaluating four core areas:
- **Exploratory Analysis**: Assessing your ability to thoroughly investigate, analyze, and comprehend the data.
- **Data Modeling**: Your ability to structure and organize data meaningfully.
- **SQL Code Efficiency**: Reviewing how you optimize your SQL queries for performance.
- **Project Organization and Clarity**: Examining how you structure and document your work for ease of understanding and collaboration.

---

## Setup Instructions

1. **Prerequisites**: Download Docker Desktop (if not already installed) using the [official website](https://www.docker.com/), install, and launch it.
2. **Repository**: Fork the project repository to your GitHub account and clone the forked repository to your local device.
3. **Database Spin-up**: Open your terminal, navigate to the project directory, and start the services:
   ```bash
   docker compose up
   ```
4. **Database Credentials**: A local Postgres database will start up with the following credentials:
   - **Host**: `localhost`
   - **User**: `admin`
   - **Password**: `admin`
   - **Port**: `5432`
5. **Connection**: Connect to the database via your preferred database client (e.g. DataGrip, DBeaver, PGAdmin, etc.).
6. **DBT Installation**: Install `dbt-core` and `dbt-postgres` in your preferred python environment using pip.
7. **Testing DBT**: Run `dbt run` with the test model and check the `public_pipedrive_analytics` schema to verify the results of the initial test model.

---

## Project Requirements

1. **Clean up**: Remove the test model once you verify that the setup is working correctly.
2. **Source Analysis**: Dive deep into the Pipedrive CRM source data to gain a thorough understanding of all its details. (Researching Pipedrive CRM terms is recommended).
3. **DBT Layers**: Define DBT sources and build the necessary layers organizing the data flow for optimal relevance and maintainability.
4. **Reporting Model**: Build a reporting model named `rep_sales_funnel_monthly` with monthly intervals. This model must track the sales funnel steps (see [funnel_specs.md](file:///Users/jimmypang/AntigravityProjects/dbt_enpal_assessment/prompts/funnel_specs.md)).
5. **Key Guidelines**:
   - **Future-Proofing**: The data layers created should not only serve this one report; they must serve other requests and KPIs in the future. Focus heavily on modeling clean data flow rather than just the final report.
   - **Submission**: Commit all changes, push them, create a Pull Request on your fork, and send the repository link. Also compress the project folder into a `.zip` file and reply to the email with it.
   - **Timeline**: 5 working days.
