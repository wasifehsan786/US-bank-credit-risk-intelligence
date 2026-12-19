"""Checks on the committed raw extract and the exported marts."""
from pathlib import Path

import pandas as pd
import pytest

ROOT = Path(__file__).resolve().parents[1]
RAW, MARTS = ROOT / "data" / "raw", ROOT / "data" / "marts"


@pytest.fixture(scope="module")
def fin():
    return pd.concat([pd.read_parquet(p, columns=["CERT", "REPDTE", "NCLNLS", "P9LNLS", "NALNLS", "ASSET"])
                      for p in sorted((RAW / "financials").glob("*.parquet"))])


def test_one_row_per_bank_quarter(fin):
    assert not fin.duplicated(["CERT", "REPDTE"]).any()


def test_noncurrent_is_90_days_plus_nonaccrual(fin):
    assert (fin["NCLNLS"] == fin["P9LNLS"] + fin["NALNLS"]).all()


def test_every_quarter_present(fin):
    q = sorted(fin["REPDTE"].unique())
    assert q[0] == 20141231 and len(q) == 48


def test_marts_row_counts_match():
    fact = pd.read_parquet(MARTS / "fact_bank_quarter.parquet", columns=["cert", "quarter_end"])
    watch = pd.read_parquet(MARTS / "fact_watchlist.parquet", columns=["cert", "quarter_end"])
    assert len(fact) == len(watch) and not fact.duplicated().any()


def test_reconciliation_holds():
    rec = pd.read_parquet(MARTS / "reconciliation_summary.parquet")
    pct = rec["agree_pct"] / (100 if rec["agree_pct"].max() > 1 else 1)
    assert (pct >= 0.995).all(), rec


def test_backtest_detection_falls_as_threshold_rises():
    bt = pd.read_parquet(MARTS / "watchlist_backtest.parquet").sort_values("min_rule_hits")
    det = "detection_pct"
    assert bt[det].is_monotonic_decreasing
