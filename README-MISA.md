# Solution Overview

I tried to provide a simplified solution that covers fundamental data modeling while simulating a production-like setup.

In general, the project includes:
- Three layers: `stage`, `intermediate`, and `marts` (with two simple dimensions and two versions of the requested report)
- Simple yml files describing models and key columns
- Basic data tests (`not_null`, `unique`, `relationships`, `unique_combination_of_columns`), a production solution would include more comprehensive generic and custom tests
- Defined sources with descriptions based on my understanding
- A dbt service added to `docker-compose`, with the profile configured accordingly
- A minimal `dbt_project.yml`, using views for `stage` and `intermediate`, and tables for `marts`; production setups would typically use more layered materialization
- Two macros: one for reusable deduplication logic and one for enabling pivot functionality missing in PostgreSQL

Regarding the requested report, based on experience and common practices, activity-based funnel steps (2.1 and 3.1) should be linked to deals and users and respect event order. However, only a small number of sample records follow this pattern.

To keep the solution simple, I provided:
- v1: buckets activities without considering event order  
- v2: partially considers event sequence

Misa Krusec