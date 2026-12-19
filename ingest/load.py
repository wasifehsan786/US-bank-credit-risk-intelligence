"""Load the raw snapshots into PostgreSQL (schema `raw`). dbt builds everything else from here.

    PGHOST=localhost PGUSER=postgres PGDATABASE=bank_risk python -m ingest.load

Connection settings come from the standard PG* environment variables.
"""

from __future__ import annotations

import io
from pathlib import Path

import pandas as pd
import psycopg

RAW = Path(__file__).resolve().parents[1] / "data" / "raw"


def pg_type(series: pd.Series) -> str:
    kind = series.dtype.kind
    if kind in "iu" or str(series.dtype) == "Int64":
        return "bigint"
    if kind == "f":
        return "double precision"
    return "text"


def copy_frame(cur: psycopg.Cursor, df: pd.DataFrame, table: str) -> None:
    cols = [c.lower() for c in df.columns]
    ddl = ", ".join(f"{c} {pg_type(df[o])}" for c, o in zip(cols, df.columns))
    cur.execute(f"drop table if exists raw.{table} cascade")
    cur.execute(f"create table raw.{table} ({ddl})")
    buf = io.StringIO()
    df.to_csv(buf, index=False, header=False, na_rep="")
    buf.seek(0)
    with cur.copy(f"copy raw.{table} ({', '.join(cols)}) from stdin with (format csv, null '')") as cp:
        while chunk := buf.read(1 << 20):
            cp.write(chunk)
    cur.execute(f"select count(*) from raw.{table}")
    n = cur.fetchone()[0]
    if n != len(df):
        raise ValueError(f"raw.{table}: loaded {n} rows, expected {len(df)}")
    print(f"raw.{table}: {n:,} rows")


def main() -> None:
    financials = pd.concat([pd.read_parquet(p) for p in sorted((RAW / "financials").glob("*.parquet"))],
                           ignore_index=True)
    failures = pd.read_csv(RAW / "failures.csv.gz")
    institutions = pd.read_csv(RAW / "institutions.csv.gz")
    with psycopg.connect() as conn, conn.cursor() as cur:
        cur.execute("create schema if not exists raw")
        copy_frame(cur, financials, "financials")
        copy_frame(cur, failures, "failures")
        copy_frame(cur, institutions, "institutions")


if __name__ == "__main__":
    main()
