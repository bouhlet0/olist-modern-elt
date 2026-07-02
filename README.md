# Olist Modern ELT Analytics Pipeline

[![Python Version](https://img.shields.io/badge/python-3.11+-blue.svg?style=flat\&logo=python\&logoColor=white)](https://docs.python.org/3.11/)
[![Package Manager](https://img.shields.io/badge/managed%20with-uv-purple.svg?style=flat\&logo=astral)](https://github.com/astral-sh/uv)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-18-blue.svg?style=flat\&logo=postgresql\&logoColor=white)](https://www.postgresql.org/docs/)
[![dbt](https://img.shields.io/badge/dbt-Core-orange.svg?style=flat\&logo=dbt\&logoColor=white)](https://docs.getdbt.com/)
[![Docker Compose](https://img.shields.io/badge/Docker%20Compose-local-blue.svg?style=flat\&logo=docker\&logoColor=white)](https://docs.docker.com/compose/)
[![Airflow](https://img.shields.io/badge/Airflow-local%20orchestration-017CEE.svg?style=flat\&logo=apacheairflow\&logoColor=white)](https://airflow.apache.org/docs/)
[![pandas](https://img.shields.io/badge/pandas-CSV%20ingestion-150458.svg?style=flat\&logo=pandas\&logoColor=white)](https://pandas.pydata.org/docs/)
[![Metabase](https://img.shields.io/badge/Metabase-BI%20dashboard-509EE3.svg?style=flat\&logo=metabase\&logoColor=white)](https://www.metabase.com/docs/)
[![Data Quality](https://img.shields.io/badge/dbt%20tests-59%20passing-brightgreen.svg?style=flat)](https://docs.getdbt.com/docs/build/data-tests)
[![License](https://img.shields.io/badge/license-MIT-green.svg?style=flat)](./LICENSE)

A local end-to-end ELT analytics pipeline built with Python, PostgreSQL, dbt, Airflow, Metabase, Docker Compose, GitHub Actions, and uv.

The project uses the Olist Brazilian E-Commerce dataset to model e-commerce orders, payments, reviews, products, sellers, and customers into analytics-ready fact and dimension tables.

The pipeline ingests raw CSV files into PostgreSQL, transforms the data with dbt into staging, intermediate, and mart layers, validates the models with dbt tests, orchestrates the workflow with Airflow, and exposes business-facing tables through a Metabase dashboard.

This is a local reproducibility and portfolio project. It uses production-oriented patterns such as layered modeling, automated tests, orchestration, isolated service containers, guarded developer commands, and CI checks, but it is not presented as a production Airflow or warehouse deployment.

---

## Table of contents

- [Olist Modern ELT Analytics Pipeline](#olist-modern-elt-analytics-pipeline)
  - [Table of contents](#table-of-contents)
  - [Project goals](#project-goals)
  - [Current status](#current-status)
  - [Tech stack](#tech-stack)
  - [Dataset](#dataset)
  - [Architecture](#architecture)
  - [Repository structure](#repository-structure)
  - [Database schemas](#database-schemas)
  - [Data layers](#data-layers)
    - [Raw layer](#raw-layer)
    - [Staging layer](#staging-layer)
    - [Intermediate layer](#intermediate-layer)
    - [Mart layer](#mart-layer)
  - [Data model](#data-model)
  - [Data quality](#data-quality)
  - [Orchestration](#orchestration)
    - [DAG tasks](#dag-tasks)
    - [Airflow DAG graph](#airflow-dag-graph)
    - [Successful Airflow DAG test](#successful-airflow-dag-test)
  - [Dashboard exports](#dashboard-exports)
  - [CI/CD](#cicd)
  - [Makefile command interface](#makefile-command-interface)
  - [Setup](#setup)
    - [1. Install dependencies](#1-install-dependencies)
    - [2. Configure environment](#2-configure-environment)
    - [3. Start local services](#3-start-local-services)
    - [4. Check database connection](#4-check-database-connection)
  - [Download the dataset](#download-the-dataset)
  - [Run the pipeline](#run-the-pipeline)
    - [Option 1: Run through Airflow](#option-1-run-through-airflow)
    - [Option 2: Run locally without Airflow](#option-2-run-locally-without-airflow)
    - [Load selected raw tables](#load-selected-raw-tables)
    - [View the dashboard in Metabase](#view-the-dashboard-in-metabase)
  - [Run dbt manually](#run-dbt-manually)
  - [Generate dbt docs](#generate-dbt-docs)
  - [Useful PostgreSQL commands](#useful-postgresql-commands)
  - [Known source data characteristics](#known-source-data-characteristics)
  - [Project limitations](#project-limitations)
  - [Next steps](#next-steps)
  - [License](#license)

---

## Project goals

This project demonstrates core Data Engineering and Analytics Engineering skills:

- batch ingestion from CSV to PostgreSQL;
- reload-safe raw ingestion;
- raw, staging, intermediate, and mart data layers;
- SQL transformations with dbt;
- dimensional modeling with fact and dimension tables;
- source quality thinking through tests and coverage checks;
- dbt model documentation and lineage;
- local orchestration with Airflow;
- BI/dashboarding with Metabase;
- reproducible local development with Docker Compose and uv;
- guarded project commands through a Makefile;
- CI checks with GitHub Actions.

The project intentionally keeps business transformation logic in dbt rather than in the ingestion script. Python is used to move raw CSV data into PostgreSQL, while dbt handles cleaning, typing, joining, aggregation, and mart creation.

---

## Current status

Implemented:

- PostgreSQL 18 running locally through Docker Compose;
- Python ingestion script for Olist CSV files;
- reload-safe raw ingestion using truncate-and-append instead of drop-and-replace;
- raw schema with 9 source tables;
- dbt staging layer with 8 views;
- dbt intermediate layer with 2 views;
- dbt marts layer with 5 business-facing tables;
- 59 passing dbt tests;
- dbt documentation generation;
- Metabase dashboard with Overview, Breakdowns, and Data Checks tabs;
- local Airflow DAG orchestrating ingestion, dbt run, and dbt test;
- guarded Makefile commands for common local workflows;
- GitHub Actions CI for Python linting and dbt parsing/compilation.

Not implemented yet:

- cloud deployment;
- production Airflow deployment;
- external secrets manager;
- remote object storage;
- advanced data observability tools such as Soda or Great Expectations;
- incremental dbt models.

---

## Tech stack

| Tool           | Purpose                                                |
| -------------- | ------------------------------------------------------ |
| Python 3.11    | Ingestion scripting                                    |
| pandas         | CSV loading and lightweight ingestion logic            |
| SQLAlchemy     | PostgreSQL connection and table operations             |
| psycopg2       | PostgreSQL driver                                      |
| PostgreSQL 18  | Local analytical database                              |
| dbt Core       | SQL transformations, tests, documentation, and lineage |
| dbt-postgres   | dbt adapter for PostgreSQL                             |
| Airflow        | Local workflow orchestration                           |
| Metabase       | BI dashboard and business-facing exploration           |
| Docker Compose | Local service orchestration                            |
| uv             | Python dependency and environment management           |
| Make           | Guarded command interface for local workflows          |
| GitHub Actions | CI checks                                              |

---

## Dataset

Dataset: Olist Brazilian E-Commerce Public Dataset.

The source CSV files are downloaded from Kaggle and stored locally under:

```text
data/raw_csv/
```

Expected CSV files:

```text
olist_customers_dataset.csv
olist_geolocation_dataset.csv
olist_order_items_dataset.csv
olist_order_payments_dataset.csv
olist_order_reviews_dataset.csv
olist_orders_dataset.csv
olist_products_dataset.csv
olist_sellers_dataset.csv
product_category_name_translation.csv
```

CSV files are not committed to Git.

---

## Architecture

```text
Kaggle CSV files
       |
       v
Python ingestion
       |
       v
PostgreSQL raw schema
       |
       v
dbt staging views
       |
       v
dbt intermediate views
       |
       v
dbt marts tables
       |
       v
Metabase dashboard
```

The local service architecture is:

```text
Docker Compose
├── postgres              Olist analytical database
├── metabase              BI dashboard
├── airflow-postgres      Airflow metadata database
├── airflow-init          Airflow database migration
├── airflow-api-server    Airflow UI/API
├── airflow-scheduler     Airflow scheduler
└── airflow-dag-processor DAG parser
```

The Airflow DAG executes the ELT workflow:

```text
load_raw_csv_to_postgres -> dbt_run -> dbt_test
```

See also:

- `docs/architecture.md`
- `docs/data_model.md`
- `docs/data_quality.md`

---

## Repository structure

The source-controlled project structure is:

```text
olist-modern-elt/
├── airflow/
│   └── dags/
│       └── olist_elt_dag.py
├── data/
│   └── raw_csv/
├── dbt/
│   ├── olist_analytics/
│   │   ├── macros/
│   │   └── models/
│   │       ├── staging/
│   │       ├── intermediate/
│   │       └── marts/
│   └── profiles/
│       └── profiles.yml
├── docker/
│   └── airflow/
│       └── Dockerfile
├── docs/
│   ├── architecture.md
│   ├── dashboard/
│   ├── data_model.md
│   ├── data_quality.md
│   ├── orchestration/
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
├── Makefile
├── pyproject.toml
├── uv.lock
├── LICENSE
└── README.md
```

Runtime/generated folders are intentionally excluded from Git:

```text
.env
data/raw_csv/*.csv
airflow/logs/
airflow/config/
dbt/olist_analytics/logs/
dbt/olist_analytics/target/
dbt/logs/
dbt_packages/
__pycache__/
```

---

## Database schemas

| Schema         | Purpose                                       |
| -------------- | --------------------------------------------- |
| `raw`          | Source data loaded from CSV                   |
| `staging`      | Cleaned and typed dbt views                   |
| `intermediate` | Reusable aggregates and model building blocks |
| `marts`        | Business-facing facts and dimensions          |
| `audit`        | Reserved for future pipeline metadata         |

---

## Data layers

### Raw layer

The raw layer contains one table per source CSV.

| Raw table                              | Source file                             |
| -------------------------------------- | --------------------------------------- |
| `raw.raw_customers`                    | `olist_customers_dataset.csv`           |
| `raw.raw_geolocation`                  | `olist_geolocation_dataset.csv`         |
| `raw.raw_order_items`                  | `olist_order_items_dataset.csv`         |
| `raw.raw_order_payments`               | `olist_order_payments_dataset.csv`      |
| `raw.raw_order_reviews`                | `olist_order_reviews_dataset.csv`       |
| `raw.raw_orders`                       | `olist_orders_dataset.csv`              |
| `raw.raw_products`                     | `olist_products_dataset.csv`            |
| `raw.raw_sellers`                      | `olist_sellers_dataset.csv`             |
| `raw.raw_product_category_translation` | `product_category_name_translation.csv` |

The ingestion script adds technical metadata columns:

| Column         | Purpose                           |
| -------------- | --------------------------------- |
| `_ingested_at` | Timestamp when the row was loaded |
| `_source_file` | Source CSV filename               |
| `_row_number`  | Row number from the source file   |

The ingestion process is reload-safe. Existing raw tables are truncated and reloaded rather than dropped and recreated. This preserves downstream dbt view dependencies.

### Staging layer

The staging layer standardizes raw source data into clean views. It handles:

- column renaming;
- type casting;
- timestamp parsing;
- basic source normalization;
- source-level dbt tests.

Current staging models:

```text
stg_customers
stg_orders
stg_order_items
stg_order_payments
stg_order_reviews
stg_products
stg_sellers
stg_product_categories
```

The large `raw_geolocation` table is loaded into the raw layer but not yet modeled into a mart.

### Intermediate layer

The intermediate layer contains reusable aggregates used to build marts.

| Model                | Grain             | Purpose                                                                            |
| -------------------- | ----------------- | ---------------------------------------------------------------------------------- |
| `int_order_payments` | one row per order | Aggregates payment count, total payment value, max installments, and payment types |
| `int_order_reviews`  | one row per order | Aggregates review count, average review score, score range, and latest review date |

### Mart layer

The mart layer contains business-facing fact and dimension tables intended for analysis and dashboarding.

| Model             | Type      | Grain                  |
| ----------------- | --------- | ---------------------- |
| `dim_customers`   | Dimension | one row per customer   |
| `dim_products`    | Dimension | one row per product    |
| `dim_sellers`     | Dimension | one row per seller     |
| `fct_order_items` | Fact      | one row per order item |
| `fct_orders`      | Fact      | one row per order      |

---

## Data model

The current marts support analysis across:

- revenue;
- order volume;
- average order value;
- product category performance;
- seller and customer geography;
- delivery timeliness;
- review scores;
- payment behavior;
- data coverage checks.

The main analytical tables are:

```text
marts.fct_orders
marts.fct_order_items
marts.dim_customers
marts.dim_products
marts.dim_sellers
```

`fct_orders` is the order-level fact table. It joins order records with payment and review aggregates while preserving all orders, including orders with missing payment or review records.

`fct_order_items` is the order-item-level fact table. It supports product, seller, freight, and item-level revenue analysis.

`dim_products` handles missing product categories by assigning an `unknown` category in the mart layer rather than dropping affected products.

---

## Data quality

The project currently has 59 passing dbt tests.

Test coverage includes:

- primary key uniqueness checks;
- not-null checks on model identifiers and key metrics;
- accepted values tests for controlled categorical fields;
- relationship tests between fact and dimension tables;
- order-level aggregate checks through intermediate models.

Example checked assumptions:

| Area               | Example                                                                 |
| ------------------ | ----------------------------------------------------------------------- |
| Customer dimension | `customer_id` is unique and not null                                    |
| Product dimension  | `product_id` is unique and not null                                     |
| Seller dimension   | `seller_id` is unique and not null                                      |
| Order fact         | `order_id` is unique and not null                                       |
| Order item fact    | `order_id`, `order_item_id`, `product_id`, and `seller_id` are not null |
| Payments           | one payment aggregate row per order                                     |
| Reviews            | one review aggregate row per order                                      |
| Controlled values  | order status, payment type, and review score values are tested          |

Expected dbt test result:

```text
PASS=59 WARN=0 ERROR=0
```

Data quality documentation:

- `docs/data_quality.md`

---

## Orchestration

The project includes a local Airflow orchestration layer.

The DAG `olist_modern_elt` runs the ELT workflow in three steps:

```text
load_raw_csv_to_postgres -> dbt_run -> dbt_test
```

### DAG tasks

| Task                       | Command                 | Purpose                                          |
| -------------------------- | ----------------------- | ------------------------------------------------ |
| `load_raw_csv_to_postgres` | Python ingestion script | Loads all source CSV files into the `raw` schema |
| `dbt_run`                  | `dbt run`               | Builds staging, intermediate, and mart models    |
| `dbt_test`                 | `dbt test`              | Runs dbt data quality tests                      |

Airflow uses a dedicated metadata database:

```text
airflow-postgres
```

This is separate from the analytical database:

```text
postgres
```

The custom Airflow image also separates runtime dependencies:

| Runtime                       | Purpose                                      |
| ----------------------------- | -------------------------------------------- |
| Airflow base environment      | Airflow scheduler, API server, DAG processor |
| `/opt/airflow/ingestion_venv` | Python ingestion dependencies                |
| `/opt/airflow/dbt_venv`       | dbt and dbt-postgres dependencies            |

This avoids dependency conflicts between Airflow and dbt.

This setup is intended for local reproducibility and workflow demonstration. It is not a production Airflow deployment.

### Airflow DAG graph

![Airflow DAG graph](docs/orchestration/airflow-dag-graph.png)

### Successful Airflow DAG test

![Successful Airflow DAG test](docs/orchestration/airflow-dag-test.png)

---

## Dashboard exports

The Metabase dashboard is organized into three tabs:

| Dashboard tab | Purpose                                                             | Export                                                      |
| ------------- | ------------------------------------------------------------------- | ----------------------------------------------------------- |
| Overview      | Executive KPIs and monthly revenue trend                            | `docs/dashboard/Metabase - Olist E-Commerce Overview.pdf`   |
| Breakdowns    | Product, geography, payment, review, and delivery breakdowns/graphs | `docs/dashboard/Metabase - Olist E-Commerce Breakdown.pdf`  |
| Data Checks   | Coverage checks and known data caveats                              | `docs/dashboard/Metabase - Olist E-Commerce Data Check.pdf` |

The dashboard uses only business-facing mart tables:

```text
marts.fct_orders
marts.fct_order_items
marts.dim_customers
marts.dim_products
marts.dim_sellers
```

The dashboard intentionally includes a Data Checks tab to make source data caveats visible rather than hiding them.

---

## CI/CD

GitHub Actions is used for lightweight CI checks.

The CI workflow validates:

- Python linting with Ruff;
- dbt project parsing;
- dbt compilation against a temporary PostgreSQL service.

The CI workflow does not run the full ingestion pipeline because the Kaggle CSV files are not committed to the repository. This is intentional.

The local full pipeline is validated through Airflow:

```text
load_raw_csv_to_postgres -> dbt_run -> dbt_test
```

---

## Makefile command interface

The project includes a guarded `Makefile` for common development workflows.

The Makefile checks required conditions before running commands. For example, Docker-dependent commands verify that Docker is running, service-dependent commands verify that containers are available, and ingestion commands verify that the source CSV files exist.

Show available commands:

```bash
make help
```

Common setup and service commands:

```bash
make setup
make up
make down
make restart
make ps
```

Data ingestion commands:

```bash
make download-data
make check-connection
make load-raw
make check-raw
```

dbt commands:

```bash
make dbt-run
make dbt-test
make dbt-build
make dbt-docs-generate
make dbt-docs-serve
```

Airflow commands:

```bash
make airflow-url
make airflow-trigger
make airflow-logs
make airflow-test-load
make airflow-test-dbt-run
make airflow-test-dbt-test
```

Metabase command:

```bash
make metabase-url
```

Quality and maintenance commands:

```bash
make lint
make ci-check
make psql
make clean-dbt-artifacts
make clean-airflow-logs
```

Example guard behavior:

```text
ERROR: PostgreSQL container is not running. Run: make up
```

The Makefile is the recommended interface for local project operation. Raw commands are still documented below for transparency and debugging.

---

## Setup

### 1. Install dependencies

Recommended:

```bash
make setup
```

Equivalent raw command:

```bash
uv sync
```

### 2. Configure environment

Create a local `.env` file:

```bash
cp .env.example .env
```

Expected environment values:

```env
POSTGRES_HOST=localhost
POSTGRES_PORT=5432
POSTGRES_DB=olist_dw
POSTGRES_USER=olist
POSTGRES_PASSWORD=olist
POSTGRES_SCHEMA_RAW=raw
```

Inside Dockerized Airflow, the PostgreSQL host is set to `postgres` through Docker Compose. This allows the same code and dbt profile to work both locally and inside containers.

### 3. Start local services

Recommended:

```bash
make up
```

Equivalent raw command:

```bash
docker compose up -d
```

This starts:

```text
PostgreSQL
Metabase
Airflow metadata database
Airflow init
Airflow scheduler
Airflow DAG processor
Airflow API server
```

Check containers:

```bash
make ps
```

### 4. Check database connection

Recommended:

```bash
make check-connection
```

Expected output:

```text
Connected to database=olist_dw, user=olist
```

---

## Download the dataset

Configure Kaggle credentials first.

Expected location:

```text
~/.kaggle/kaggle.json
```

Then run:

```bash
make download-data
```

Equivalent raw command:

```bash
./scripts/download_data.sh
```

The CSV files will be downloaded to:

```text
data/raw_csv/
```

CSV files are local-only and ignored by Git.

---

## Run the pipeline

### Option 1: Run through Airflow

Start services:

```bash
make up
```

Open Airflow:

```bash
make airflow-url
```

Then open:

```text
http://localhost:8080
```

Find the DAG:

```text
olist_modern_elt
```

Trigger the DAG from the command line:

```bash
make airflow-trigger
```

Or trigger it manually from the Airflow UI.

Expected task result:

```text
load_raw_csv_to_postgres  success
dbt_run                   success
dbt_test                  success
```

### Option 2: Run locally without Airflow

Load raw data:

```bash
make load-raw
```

Run dbt:

```bash
make dbt-run
make dbt-test
```

Equivalent raw commands:

```bash
uv run python -m ingestion.load_raw
uv run dbt run --project-dir dbt/olist_analytics --profiles-dir dbt/profiles
uv run dbt test --project-dir dbt/olist_analytics --profiles-dir dbt/profiles
```

### Load selected raw tables

The ingestion script supports loading only selected raw tables:

```bash
uv run python -m ingestion.load_raw --only raw_orders raw_order_items
```

Check raw table counts:

```bash
make check-raw
```

### View the dashboard in Metabase

Metabase runs as part of the Docker Compose stack.

Print the URL:

```bash
make metabase-url
```

Then open:

```text
http://localhost:3000
```

The dashboard is built on top of the `marts` schema and uses the following business-facing tables:

```text
marts.fct_orders
marts.fct_order_items
marts.dim_customers
marts.dim_products
marts.dim_sellers
```

After the pipeline has completed successfully, refresh the Metabase dashboard if needed so it reflects the latest mart tables.

The exported dashboard PDFs are available under:

```text
docs/dashboard/
```

---

## Run dbt manually

Run models:

```bash
make dbt-run
```

Run tests:

```bash
make dbt-test
```

Expected test result:

```text
PASS=59 WARN=0 ERROR=0
```

Run a specific model:

```bash
uv run dbt run --project-dir dbt/olist_analytics --profiles-dir dbt/profiles --select fct_orders
```

Run tests for a specific model:

```bash
uv run dbt test --project-dir dbt/olist_analytics --profiles-dir dbt/profiles --select fct_orders
```

Run full dbt build:

```bash
make dbt-build
```

---

## Generate dbt docs

Generate documentation:

```bash
make dbt-docs-generate
```

Serve documentation locally:

```bash
make dbt-docs-serve
```

Then open:

```text
http://localhost:8080
```

If Airflow is already using port `8080`, stop Airflow or serve dbt docs on a different port.

---

## Useful PostgreSQL commands

Open `psql`:

```bash
make psql
```

Equivalent raw command:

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

Check model row counts:

```sql
select 'dim_customers' as model_name, count(*) as row_count from marts.dim_customers
union all
select 'dim_products' as model_name, count(*) as row_count from marts.dim_products
union all
select 'dim_sellers' as model_name, count(*) as row_count from marts.dim_sellers
union all
select 'fct_orders' as model_name, count(*) as row_count from marts.fct_orders
union all
select 'fct_order_items' as model_name, count(*) as row_count from marts.fct_order_items
order by model_name;
```

Exit:

```sql
\q
```

---

## Known source data characteristics

A few source data characteristics are handled intentionally:

- 610 products have missing source categories;
- 1 order has no payment aggregate;
- 768 orders have no review aggregate;
- sparse edge months exist at the beginning and end of the order date range.

These cases are preserved rather than silently removed.

In the mart layer:

- missing product categories are represented as `unknown`;
- order records are preserved even when payment or review aggregates are missing;
- dashboard coverage checks make these caveats visible.

---

## Project limitations

This project is intentionally scoped as a local analytics engineering pipeline.

Current limitations:

- CSV files are loaded from local disk, not object storage;
- Airflow runs locally through Docker Compose;
- secrets are handled through local environment variables;
- the pipeline uses full refresh-style raw ingestion rather than incremental ingestion;
- the warehouse is PostgreSQL, not a cloud analytical warehouse;
- Metabase runs locally;
- Airflow logs and dbt runtime artifacts are local container-mounted files;
- advanced observability tools are not yet implemented.

These limitations are acceptable for the current project goal: demonstrating a reproducible, end-to-end ELT workflow with clear modeling, testing, orchestration, dashboarding, and local developer ergonomics.

---

## Next steps

Potential improvements:

- add an architecture diagram to `docs/screenshots/`;
- add source freshness checks;
- add incremental dbt models for selected facts;
- add data observability checks with Soda or Great Expectations;
- add a dedicated audit table for pipeline run metadata;
- add more dashboard screenshots to the README;
- add a lightweight data dictionary for mart columns;
- add geolocation-based analysis using `raw_geolocation`;
- improve Airflow login/local auth setup documentation.

---

## License

This project is licensed under the MIT License.
