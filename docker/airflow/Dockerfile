FROM apache/airflow:3.2.2-python3.11

USER root

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        git \
        curl \
        gcc \
        build-essential \
        libpq-dev \
        python3-venv \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

USER airflow

# Isolated environment for Python ingestion.
RUN python -m venv /opt/airflow/ingestion_venv \
    && /opt/airflow/ingestion_venv/bin/pip install --no-cache-dir --upgrade pip \
    && /opt/airflow/ingestion_venv/bin/pip install --no-cache-dir \
        pandas \
        sqlalchemy \
        psycopg2-binary \
        python-dotenv

# Isolated environment for dbt.
RUN python -m venv /opt/airflow/dbt_venv \
    && /opt/airflow/dbt_venv/bin/pip install --no-cache-dir --upgrade pip \
    && /opt/airflow/dbt_venv/bin/pip install --no-cache-dir \
        dbt-postgres==1.10.2
