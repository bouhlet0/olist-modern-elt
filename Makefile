.PHONY: help setup up down restart ps logs \
        download-data check-connection load-raw check-raw \
        dbt-run dbt-test dbt-build dbt-docs-generate dbt-docs-serve \
        airflow-logs airflow-trigger airflow-test-load airflow-test-dbt-run airflow-test-dbt-test \
        metabase-url airflow-url psql lint ci-check clean-dbt-artifacts clean-airflow-logs \
        check-docker check-env check-csv-data check-postgres check-airflow-api check-airflow-scheduler check-metabase

DBT_PROJECT_DIR := dbt/olist_analytics
DBT_PROFILES_DIR := dbt/profiles
AIRFLOW_DAG_ID := olist_modern_elt

POSTGRES_CONTAINER := olist_postgres
AIRFLOW_API_CONTAINER := olist_airflow_api_server
AIRFLOW_SCHEDULER_CONTAINER := olist_airflow_scheduler
METABASE_CONTAINER := olist_metabase

help:
	@echo "Available commands:"
	@echo ""
	@echo "Setup and services:"
	@echo "  make setup                 Install Python dependencies with uv"
	@echo "  make up                    Start Docker Compose services"
	@echo "  make down                  Stop Docker Compose services"
	@echo "  make restart               Restart Docker Compose services"
	@echo "  make ps                    Show running containers"
	@echo "  make logs                  Follow all Docker Compose logs"
	@echo ""
	@echo "Data ingestion:"
	@echo "  make download-data         Download Olist CSV files from Kaggle"
	@echo "  make check-connection      Check PostgreSQL connection"
	@echo "  make load-raw              Load all raw CSV files into PostgreSQL"
	@echo "  make check-raw             Show raw table row counts"
	@echo ""
	@echo "dbt:"
	@echo "  make dbt-run               Run dbt models"
	@echo "  make dbt-test              Run dbt tests"
	@echo "  make dbt-build             Run dbt build"
	@echo "  make dbt-docs-generate     Generate dbt docs"
	@echo "  make dbt-docs-serve        Serve dbt docs locally"
	@echo ""
	@echo "Airflow:"
	@echo "  make airflow-url           Print Airflow URL"
	@echo "  make airflow-logs          Follow Airflow service logs"
	@echo "  make airflow-trigger       Trigger the Airflow DAG"
	@echo "  make airflow-test-load     Test Airflow load_raw task"
	@echo "  make airflow-test-dbt-run  Test Airflow dbt_run task"
	@echo "  make airflow-test-dbt-test Test Airflow dbt_test task"
	@echo ""
	@echo "Metabase:"
	@echo "  make metabase-url          Print Metabase URL"
	@echo ""
	@echo "Quality and maintenance:"
	@echo "  make lint                  Run Ruff"
	@echo "  make ci-check              Run local CI-style checks"
	@echo "  make psql                  Open psql in the Olist database"
	@echo "  make clean-dbt-artifacts   Remove local dbt logs and target artifacts"
	@echo "  make clean-airflow-logs    Remove local Airflow logs"

# Guard checks
check-docker:
	@command -v docker >/dev/null 2>&1 || (echo "ERROR: Docker CLI is not installed or not on PATH." && exit 1)
	@docker info >/dev/null 2>&1 || (echo "ERROR: Docker daemon is not running. Start Docker Desktop or the Docker service." && exit 1)

check-env:
	@test -f .env || (echo "ERROR: .env file not found. Run: cp .env.example .env" && exit 1)

check-csv-data:
	@test -f data/raw_csv/olist_orders_dataset.csv || (echo "ERROR: Olist CSV files not found. Run: make download-data" && exit 1)
	@test -f data/raw_csv/olist_order_items_dataset.csv || (echo "ERROR: Olist CSV files not found. Run: make download-data" && exit 1)
	@test -f data/raw_csv/olist_order_payments_dataset.csv || (echo "ERROR: Olist CSV files not found. Run: make download-data" && exit 1)
	@test -f data/raw_csv/olist_order_reviews_dataset.csv || (echo "ERROR: Olist CSV files not found. Run: make download-data" && exit 1)
	@test -f data/raw_csv/olist_customers_dataset.csv || (echo "ERROR: Olist CSV files not found. Run: make download-data" && exit 1)
	@test -f data/raw_csv/olist_products_dataset.csv || (echo "ERROR: Olist CSV files not found. Run: make download-data" && exit 1)
	@test -f data/raw_csv/olist_sellers_dataset.csv || (echo "ERROR: Olist CSV files not found. Run: make download-data" && exit 1)
	@test -f data/raw_csv/olist_geolocation_dataset.csv || (echo "ERROR: Olist CSV files not found. Run: make download-data" && exit 1)
	@test -f data/raw_csv/product_category_name_translation.csv || (echo "ERROR: Olist CSV files not found. Run: make download-data" && exit 1)

check-postgres: check-docker
	@docker ps --format '{{.Names}}' | grep -q '^$(POSTGRES_CONTAINER)$$' || (echo "ERROR: PostgreSQL container is not running. Run: make up" && exit 1)
	@docker inspect --format='{{.State.Health.Status}}' $(POSTGRES_CONTAINER) 2>/dev/null | grep -q '^healthy$$' || (echo "ERROR: PostgreSQL container is not healthy yet. Wait a few seconds or check: docker logs $(POSTGRES_CONTAINER)" && exit 1)

check-airflow-api: check-docker
	@docker ps --format '{{.Names}}' | grep -q '^$(AIRFLOW_API_CONTAINER)$$' || (echo "ERROR: Airflow API server is not running. Run: make up" && exit 1)
	@docker ps --filter "name=$(AIRFLOW_API_CONTAINER)" --filter "status=running" --format '{{.Names}}' | grep -q '^$(AIRFLOW_API_CONTAINER)$$' || (echo "ERROR: Airflow API server is not running. Check: docker logs $(AIRFLOW_API_CONTAINER)" && exit 1)

check-airflow-scheduler: check-docker
	@docker ps --format '{{.Names}}' | grep -q '^$(AIRFLOW_SCHEDULER_CONTAINER)$$' || (echo "ERROR: Airflow scheduler is not running. Run: make up" && exit 1)
	@docker ps --filter "name=$(AIRFLOW_SCHEDULER_CONTAINER)" --filter "status=running" --format '{{.Names}}' | grep -q '^$(AIRFLOW_SCHEDULER_CONTAINER)$$' || (echo "ERROR: Airflow scheduler is not running. Check: docker logs $(AIRFLOW_SCHEDULER_CONTAINER)" && exit 1)

check-metabase: check-docker
	@docker ps --format '{{.Names}}' | grep -q '^$(METABASE_CONTAINER)$$' || (echo "ERROR: Metabase container is not running. Run: make up" && exit 1)

# Setup and services
setup:
	uv sync

up: check-docker check-env
	docker compose up -d

down: check-docker
	docker compose down

restart: check-docker check-env
	docker compose down
	docker compose up -d

ps: check-docker
	docker ps

logs: check-docker
	docker compose logs -f

# Data ingestion
download-data:
	./scripts/download_data.sh

check-connection: check-env check-postgres
	uv run python -m ingestion.check_connection

load-raw: check-env check-postgres check-csv-data
	uv run python -m ingestion.load_raw

check-raw: check-env check-postgres
	uv run python -m ingestion.check_raw_tables

# dbt
dbt-run: check-env check-postgres
	uv run dbt run --project-dir $(DBT_PROJECT_DIR) --profiles-dir $(DBT_PROFILES_DIR)

dbt-test: check-env check-postgres
	uv run dbt test --project-dir $(DBT_PROJECT_DIR) --profiles-dir $(DBT_PROFILES_DIR)

dbt-build: check-env check-postgres
	uv run dbt build --project-dir $(DBT_PROJECT_DIR) --profiles-dir $(DBT_PROFILES_DIR)

dbt-docs-generate: check-env check-postgres
	uv run dbt docs generate --project-dir $(DBT_PROJECT_DIR) --profiles-dir $(DBT_PROFILES_DIR)

dbt-docs-serve: check-env check-postgres
	uv run dbt docs serve --project-dir $(DBT_PROJECT_DIR) --profiles-dir $(DBT_PROFILES_DIR)

# Airflow
airflow-url: check-airflow-api
	@echo "Airflow UI: http://localhost:8080"

airflow-logs: check-docker
	docker compose logs -f airflow-api-server airflow-scheduler airflow-dag-processor

airflow-trigger: check-airflow-api check-airflow-scheduler check-postgres check-csv-data
	docker compose run --rm --entrypoint bash airflow-scheduler -c "python -m airflow dags trigger $(AIRFLOW_DAG_ID)"

airflow-test-load: check-airflow-api check-airflow-scheduler check-postgres check-csv-data
	docker compose run --rm --entrypoint bash airflow-scheduler -c "python -m airflow tasks test $(AIRFLOW_DAG_ID) load_raw_csv_to_postgres 2026-07-02"

airflow-test-dbt-run: check-airflow-api check-airflow-scheduler check-postgres
	docker compose run --rm --entrypoint bash airflow-scheduler -c "python -m airflow tasks test $(AIRFLOW_DAG_ID) dbt_run 2026-07-02"

airflow-test-dbt-test: check-airflow-api check-airflow-scheduler check-postgres
	docker compose run --rm --entrypoint bash airflow-scheduler -c "python -m airflow tasks test $(AIRFLOW_DAG_ID) dbt_test 2026-07-02"

# Metabase
metabase-url: check-metabase
	@echo "Metabase UI: http://localhost:3000"


# Quality and maintenance
psql: check-postgres
	docker exec -it $(POSTGRES_CONTAINER) psql -U olist -d olist_dw

lint:
	uv run ruff check .

ci-check: check-env check-postgres
	uv run ruff check .
	uv run dbt parse --project-dir $(DBT_PROJECT_DIR) --profiles-dir $(DBT_PROFILES_DIR)
	uv run dbt compile --project-dir $(DBT_PROJECT_DIR) --profiles-dir $(DBT_PROFILES_DIR)

clean-dbt-artifacts:
	rm -rf dbt/logs
	rm -rf dbt/olist_analytics/logs
	rm -rf dbt/olist_analytics/target

clean-airflow-logs:
	rm -rf airflow/logs/*