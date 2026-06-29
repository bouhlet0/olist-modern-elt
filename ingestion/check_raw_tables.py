from sqlalchemy import create_engine, text

from ingestion.config import POSTGRES_SCHEMA_RAW, get_postgres_uri
from ingestion.load_raw import CSV_TO_TABLE


def main() -> None:
    engine = create_engine(get_postgres_uri())

    with engine.connect() as conn:
        for table_name in CSV_TO_TABLE.values():
            result = conn.execute(
                text(f"select count(*) from {POSTGRES_SCHEMA_RAW}.{table_name}")
            )
            row_count = result.scalar_one()
            print(f"{POSTGRES_SCHEMA_RAW}.{table_name}: {row_count} rows")


if __name__ == "__main__":
    main()