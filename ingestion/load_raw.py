from datetime import datetime, timezone
from pathlib import Path
import argparse

import pandas as pd
from sqlalchemy import create_engine, inspect, text

from ingestion.config import POSTGRES_SCHEMA_RAW, get_postgres_uri


PROJECT_ROOT = Path(__file__).resolve().parents[1]
CSV_DIR = PROJECT_ROOT / "data" / "raw_csv"

CSV_TO_TABLE = {
    "olist_customers_dataset.csv": "raw_customers",
    "olist_geolocation_dataset.csv": "raw_geolocation",
    "olist_order_items_dataset.csv": "raw_order_items",
    "olist_order_payments_dataset.csv": "raw_order_payments",
    "olist_order_reviews_dataset.csv": "raw_order_reviews",
    "olist_orders_dataset.csv": "raw_orders",
    "olist_products_dataset.csv": "raw_products",
    "olist_sellers_dataset.csv": "raw_sellers",
    "product_category_name_translation.csv": "raw_product_category_translation",
}


def load_csv_to_postgres(filename: str, table_name: str) -> None:
    path = CSV_DIR / filename

    if not path.exists():
        raise FileNotFoundError(f"Missing expected CSV file: {path}")

    df = pd.read_csv(path)

    df["_ingested_at"] = datetime.now(timezone.utc)
    df["_source_file"] = filename
    df["_row_number"] = range(1, len(df) + 1)

    engine = create_engine(get_postgres_uri())

    table_exists = inspect(engine).has_table(table_name, schema=POSTGRES_SCHEMA_RAW)

    if table_exists:
        with engine.begin() as connection:
            connection.execute(
                text(f'TRUNCATE TABLE "{POSTGRES_SCHEMA_RAW}"."{table_name}"')
            )

        df.to_sql(
            table_name,
            engine,
            schema=POSTGRES_SCHEMA_RAW,
            if_exists="append",
            index=False,
            chunksize=50_000,
            method="multi",
        )
    else:
        df.to_sql(
            table_name,
            engine,
            schema=POSTGRES_SCHEMA_RAW,
            if_exists="fail",
            index=False,
            chunksize=50_000,
            method="multi",
        )

    print(f"Loaded {filename} into {POSTGRES_SCHEMA_RAW}.{table_name}: {len(df)} rows")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--only",
        nargs="*",
        help="Optional list of target raw tables to load, e.g. raw_orders raw_customers",
    )
    args = parser.parse_args()

    selected_tables = set(args.only) if args.only else None

    for filename, table_name in CSV_TO_TABLE.items():
        if selected_tables and table_name not in selected_tables:
            continue

        load_csv_to_postgres(filename, table_name)


if __name__ == "__main__":
    main()