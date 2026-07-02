# Olist Modern ELT Analytics Pipeline

[![Python Version](https://img.shields.io/badge/python-3.11+-blue.svg?style=flat&logo=python&logoColor=white)](https://docs.python.org/3.11/)
[![Package Manager](https://img.shields.io/badge/managed%20with-uv-purple.svg?style=flat&logo=astral)](https://github.com/astral-sh/uv)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-18-blue.svg?style=flat&logo=postgresql&logoColor=white)](https://www.postgresql.org/docs/)
[![dbt](https://img.shields.io/badge/dbt-Core-orange.svg?style=flat&logo=dbt&logoColor=white)](https://docs.getdbt.com/)
[![Docker Compose](https://img.shields.io/badge/Docker%20Compose-local-blue.svg?style=flat&logo=docker&logoColor=white)](https://docs.docker.com/compose/)
[![pandas](https://img.shields.io/badge/pandas-CSV%20ingestion-150458.svg?style=flat&logo=pandas&logoColor=white)](https://pandas.pydata.org/docs/)
[![Metabase](https://img.shields.io/badge/Metabase-BI%20dashboard-509EE3.svg?style=flat&logo=metabase&logoColor=white)](https://www.metabase.com/docs/)
[![Data Quality](https://img.shields.io/badge/dbt%20tests-59%20passing-brightgreen.svg?style=flat)](https://docs.getdbt.com/docs/build/data-tests)
[![License](https://img.shields.io/badge/license-MIT-green.svg?style=flat)](./LICENSE)

A local end-to-end ELT analytics pipeline built with Python, PostgreSQL, dbt, Docker Compose, and uv.

The project uses the Olist Brazilian E-Commerce dataset to model e-commerce orders, payments, reviews, products, sellers, and customers into analytics-ready fact and dimension tables.

## Project goals

This project demonstrates core Data Engineering and Analytics Engineering skills:

- batch ingestion from CSV to PostgreSQL;
- raw, staging, intermediate, and mart data layers;
- SQL transformations with dbt;
- dimensional modeling;
- data quality tests;
- reproducible local development with Docker Compose and uv;
- dbt documentation and lineage.

## Current status

Implemented:

- PostgreSQL running locally through Docker Compose;
- Python ingestion script for Olist CSV files;
- raw schema with 9 source tables;
- dbt staging layer with 8 views;
- dbt intermediate layer with 2 views;
- dbt marts layer with 5 tables;
- 59 passing dbt tests.
- Metabase dashboard with Overview, Breakdowns, and Data Checks tabs.

Planned:

- BI dashboard with Metabase or Superset;
- orchestration with Airflow;
- additional data quality checks with Soda or Great Expectations;
- GitHub Actions CI;
- screenshots and architecture diagrams.

## Tech stack

| Tool | Purpose |
| --- | --- |
| Python | CSV ingestion |
| pandas | CSV loading and lightweight ingestion logic |
| PostgreSQL | Local analytical database |
| dbt Core | SQL transformations, tests, and docs |
| Docker Compose | Local services |
| uv | Python dependency and environment management |

## Dataset

Dataset: Olist Brazilian E-Commerce Public Dataset.

The source CSV files are downloaded from Kaggle and stored locally under:

```text
data/raw_csv/
```

CSV files are not committed to Git.

## Repository structure

```text
olist-modern-elt/
├── data/
│   └── raw_csv/
├── dbt/
│   └── olist_analytics/
├── docs/
│   ├── architecture.md
│   ├── data_model.md
│   ├── data_quality.md
│   └── screenshots/
├── ingestion/
│   ├── check_connection.py
│   ├── check_raw_tables.py
│   ├── config.py
│   └── load_raw.py
├── scripts/
│   ├── download_data.sh
│   └── init_db.sql
├── docker-compose.yml
├── pyproject.toml
├── uv.lock
└── README.md
```

## Architecture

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

See:

- `docs/architecture.md`
- `docs/data_model.md`
- `docs/data_quality.md`

## Database schemas

| Schema | Purpose |
| --- | --- |
| `raw` | Source data loaded from CSV |
| `staging` | Cleaned dbt views |
| `intermediate` | Reusable aggregates |
| `marts` | Business-facing facts and dimensions |
| `audit` | Reserved for future pipeline metadata |

## Data model

Current marts:

| Model | Type | Grain |
| --- | --- | --- |
| `dim_customers` | Dimension | one row per customer |
| `dim_products` | Dimension | one row per product |
| `dim_sellers` | Dimension | one row per seller |
| `fct_order_items` | Fact | one row per order item |
| `fct_orders` | Fact | one row per order |

## Dashboard exports

The Metabase dashboard is organized into three tabs:

| Dashboard tab | Purpose | Export |
| --- | --- | --- |
| Overview | Executive KPIs and monthly revenue trend | `docs/dashboard/Metabase - Olist E-Commerce Overview.pdf` |
| Breakdowns | Product, geography, payment, review, and delivery breakdowns/graphs | `docs/dashboard/Metabase - Olist E-Commerce Breakdown.pdf` |
| Data Checks | Coverage checks and known data caveats | `docs/dashboard/Metabase - Olist E-Commerce Data Check.pdf` |

The dashboard uses only business-facing mart tables:

- `marts.fct_orders`
- `marts.fct_order_items`
- `marts.dim_customers`
- `marts.dim_products`
- `marts.dim_sellers`

## Setup

### 1. Install dependencies

This project uses `uv`.

```bash
uv sync
```

### 2. Configure environment

Create a local `.env` file:

```bash
cp .env.example .env
```

### 3. Start PostgreSQL

```bash
docker compose up -d
```

Verify the container is running:

```bash
docker ps
```

### 4. Check database connection

```bash
uv run python -m ingestion.check_connection
```

Expected output:

```text
Connected to database=olist_dw, user=olist
```

## Download the dataset

Configure Kaggle credentials first.

Expected location:

```text
~/.kaggle/kaggle.json
```

Then run:

```bash
./scripts/download_data.sh
```

The CSV files will be downloaded to:

```text
data/raw_csv/
```

## Load raw data

```bash
uv run python -m ingestion.load_raw
```

To load only selected raw tables:

```bash
uv run python -m ingestion.load_raw --only raw_orders raw_order_items
```

Check raw table counts:

```bash
uv run python -m ingestion.check_raw_tables
```

## Run dbt

```bash
uv run dbt run --project-dir dbt/olist_analytics
uv run dbt test --project-dir dbt/olist_analytics
```

Expected test result:

```text
PASS=59 WARN=0 ERROR=0
```

## Generate dbt docs

```bash
uv run dbt docs generate --project-dir dbt/olist_analytics
uv run dbt docs serve --project-dir dbt/olist_analytics
```

## Useful PostgreSQL commands

Open `psql`:

```bash
docker exec -it olist_postgres psql -U olist -d olist_dw
```

List raw tables:

```sql
\dt raw.*
```

List staging views:

```sql
\dv staging.*
```

List intermediate views:

```sql
\dv intermediate.*
```

List mart tables:

```sql
\dt marts.*
```

Exit:

```sql
\q
```

## Data quality notes

The project currently has 59 passing dbt tests.

A few source data characteristics are handled intentionally:

- 610 products have missing source categories;
- 1 order has no payment aggregate;
- 768 orders have no review aggregate.

These cases are preserved rather than silently removed.

## Next steps

- Add Airflow orchestration.
- Add Soda or Great Expectations checks.
- Add screenshots and diagrams.
