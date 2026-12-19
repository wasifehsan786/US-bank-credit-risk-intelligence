"""Download the raw snapshots into data/raw.

    python -m ingest.run                 # 2015 Q1 to the latest quarter
    python -m ingest.run --start 2020    # shorter window for a quick look
"""

from __future__ import annotations

import argparse
from datetime import date
from pathlib import Path

import pandas as pd

from .fdic import fetch
from .fields import FAILURE_FIELDS, FINANCIAL_FIELDS, INSTITUTION_FIELDS, RATIO_FIELDS

RAW = Path(__file__).resolve().parents[1] / "data" / "raw"


def quarter_ends(start_year: int, end: date) -> list[str]:
    out = []
    for y in range(start_year, end.year + 1):
        for m, d in ((3, 31), (6, 30), (9, 30), (12, 31)):
            if date(y, m, d) <= end:
                out.append(f"{y}{m:02d}{d:02d}")
    return out


def save(df: pd.DataFrame, name: str, sort: list[str]) -> None:
    """Write a small table as a sorted, gzipped CSV."""
    RAW.mkdir(parents=True, exist_ok=True)
    df = df.drop(columns=["ID"], errors="ignore").sort_values(sort, ignore_index=True)
    df.to_csv(RAW / f"{name}.csv.gz", index=False, compression={"method": "gzip", "mtime": 0})
    print(f"{name}: {len(df):,} rows")


def save_financials(df: pd.DataFrame) -> None:
    """Write the Call Report panel as one Parquet file per year (each well under GitHub's file limits).

    Dollar fields (thousands of dollars) are whole numbers, so they are stored as integers;
    the FDIC's own ratios are rounded to 6 decimals.
    """
    out = RAW / "financials"
    out.mkdir(parents=True, exist_ok=True)
    df = df.drop(columns=["ID"], errors="ignore").sort_values(["REPDTE", "CERT"], ignore_index=True)
    df["REPDTE"] = df["REPDTE"].astype(int)
    ratio_cols = [c for c in RATIO_FIELDS if c in df]
    for c in df.columns:
        if c in ratio_cols:
            df[c] = pd.to_numeric(df[c]).round(6)
        elif df[c].dtype.kind == "f":
            df[c] = df[c].round().astype("Int64")
    for year, part in df.groupby(df["REPDTE"] // 10_000):
        part.to_parquet(out / f"financials_{year}.parquet", compression="zstd", index=False)
    print(f"financials: {len(df):,} rows")


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--start", type=int, default=2015)
    args = ap.parse_args()

    parts = []
    # The prior December is needed as the opening point of the first year's average balances
    for q in [f"{args.start - 1}1231"] + quarter_ends(args.start, date.today()):
        df = fetch("financials", FINANCIAL_FIELDS, f"REPDTE:{q}", "CERT")
        if df.empty:
            continue                      # quarter not published yet
        parts.append(df)
        print(q, len(df))
    save_financials(pd.concat(parts, ignore_index=True))

    save(fetch("failures", FAILURE_FIELDS, f"FAILYR:[{args.start} TO 9999]", "CERT"), "failures", ["CERT"])

    certs = set(pd.concat(parts)["CERT"].astype(int))
    inst = fetch("institutions", INSTITUTION_FIELDS, "CERT:[1 TO 999999]", "CERT")
    save(inst[inst["CERT"].astype(int).isin(certs)], "institutions", ["CERT"])


if __name__ == "__main__":
    main()
