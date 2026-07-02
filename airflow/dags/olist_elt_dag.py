from __future__ import annotations

import pendulum

from airflow.sdk import DAG
from airflow.providers.standard.operators.bash import BashOperator


PROJECT_DIR = "/opt/airflow/project"
DBT_PROJECT_DIR = f"{PROJECT_DIR}/dbt/olist_analytics"
DBT_PROFILES_DIR = f"{PROJECT_DIR}/dbt/profiles"

INGESTION_PYTHON = "/opt/airflow/ingestion_venv/bin/python"
DBT_BIN = "/opt/airflow/dbt_venv/bin/dbt"

DBT_TARGET_PATH = "/opt/airflow/logs/dbt/target"
DBT_LOG_PATH = "/opt/airflow/logs/dbt/logs"


with DAG(
    dag_id="olist_modern_elt",
    description="Load Olist CSV data into PostgreSQL and build dbt analytics models.",
    start_date=pendulum.datetime(2026, 1, 1, tz="UTC"),
    schedule=None,
    catchup=False,
    tags=["olist", "elt", "dbt", "portfolio"],
) as dag:
    load_raw = BashOperator(
        task_id="load_raw_csv_to_postgres",
        bash_command=f"cd {PROJECT_DIR} && {INGESTION_PYTHON} -m ingestion.load_raw",
    )

    dbt_run = BashOperator(
    task_id="dbt_run",
    bash_command=(
        f"mkdir -p {DBT_TARGET_PATH} {DBT_LOG_PATH} && "
        f"cd {PROJECT_DIR} && "
        f"{DBT_BIN} run "
        f"--project-dir {DBT_PROJECT_DIR} "
        f"--profiles-dir {DBT_PROFILES_DIR} "
        f"--target-path {DBT_TARGET_PATH} "
        f"--log-path {DBT_LOG_PATH}"
    ),
)

    dbt_test = BashOperator(
    task_id="dbt_test",
    bash_command=(
        f"mkdir -p {DBT_TARGET_PATH} {DBT_LOG_PATH} && "
        f"cd {PROJECT_DIR} && "
        f"{DBT_BIN} test "
        f"--project-dir {DBT_PROJECT_DIR} "
        f"--profiles-dir {DBT_PROFILES_DIR} "
        f"--target-path {DBT_TARGET_PATH} "
        f"--log-path {DBT_LOG_PATH}"
    ),
)

    load_raw >> dbt_run >> dbt_test