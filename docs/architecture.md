# Architecture

This project implements a local modern ELT analytics pipeline for the Olist Brazilian E-Commerce dataset.

## High-level flow

```text
CSV files
   v
Python ingestion
   v
PostgreSQL raw schema
   v
dbt staging views
   v
dbt intermediate views
   v
dbt marts tables
   v
BI / analytics layer
```

## Components

| Component | Role |
| --- | --- |
| Python | Loads source CSV files into PostgreSQL raw tables |
| PostgreSQL | Local analytical database |
| dbt | SQL transformation, modeling, tests, and documentation |
| Docker Compose | Local infrastructure management |
| uv | Python environment and dependency management |

## Database schemas

| Schema | Purpose |
| --- | --- |
| `raw` | Source CSV data loaded with minimal changes |
| `staging` | Cleaned and typed dbt views, preserving source grain |
| `intermediate` | Reusable aggregation models used by marts |
| `marts` | Business-facing fact and dimension tables |
| `audit` | Reserved for pipeline metadata and future orchestration logs |

## Design principles

- Keep ingestion thin and deterministic.
- Preserve source records in the raw and staging layers.
- Apply business-friendly defaults in marts, not staging.
- Use dbt tests to validate assumptions instead of silently dropping bad records.
- Prefer explicit grains for every fact and dimension model.
