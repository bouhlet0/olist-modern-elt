from sqlalchemy import create_engine, text
from ingestion.config import get_postgres_uri


def main() -> None:
    engine = create_engine(get_postgres_uri())

    with engine.connect() as conn:
        result = conn.execute(text("select current_database(), current_user"))
        database_name, user_name = result.one()

    print(f"Connected to database={database_name}, user={user_name}")


if __name__ == "__main__":
    main()