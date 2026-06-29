import os
from dotenv import load_dotenv

load_dotenv()

def require_env(name: str) -> str:
    value = os.getenv(name)
    if value is None or value.strip() == "":
        raise RuntimeError(f"Missing required environment variable: {name}")
    return value

POSTGRES_HOST = require_env("POSTGRES_HOST")
POSTGRES_PORT = require_env("POSTGRES_PORT")
POSTGRES_DB = require_env("POSTGRES_DB")
POSTGRES_USER = require_env("POSTGRES_USER")
POSTGRES_PASSWORD = require_env("POSTGRES_PASSWORD")
POSTGRES_SCHEMA_RAW = require_env("POSTGRES_SCHEMA_RAW")

def get_postgres_uri() -> str:
    return (
        f"postgresql+psycopg2://{POSTGRES_USER}:{POSTGRES_PASSWORD}"
        f"@{POSTGRES_HOST}:{POSTGRES_PORT}/{POSTGRES_DB}"
    )