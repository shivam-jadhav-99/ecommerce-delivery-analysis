"""Shared helpers: MySQL connection, running .sql files, downloading raw data."""
import os
import urllib.request
from pathlib import Path

from sqlalchemy import create_engine, text

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "raw"
DB_NAME = "olist_db"

# Set these as environment variables if your MySQL login is different.
USER = os.getenv("MYSQL_USER", "root")
PASSWORD = os.getenv("MYSQL_PASSWORD", "")
HOST = os.getenv("MYSQL_HOST", "127.0.0.1")


def engine(database: str | None = DB_NAME):
    from sqlalchemy import URL
    return create_engine(URL.create("mysql+pymysql", USER, PASSWORD, HOST, 3306, database,
                                    query={"charset": "utf8mb4"}))


def create_database():
    with engine(None).begin() as con:
        con.execute(text(f"CREATE DATABASE IF NOT EXISTS {DB_NAME} CHARACTER SET utf8mb4"))


def run_sql_file(name: str):
    """Run every statement in sql/<name>. Comment lines are removed first."""
    lines = (ROOT / "sql" / name).read_text(encoding="utf-8").splitlines()
    script = "\n".join(l for l in lines if not l.strip().startswith("--"))
    with engine().begin() as con:
        for statement in script.split(";"):
            if statement.strip():
                con.exec_driver_sql(statement.replace("%", "%%"))


def download(url: str, filename: str) -> Path:
    RAW.mkdir(exist_ok=True)
    path = RAW / filename
    if not path.exists():
        print("Downloading", filename)
        urllib.request.urlretrieve(url, path)
    return path
