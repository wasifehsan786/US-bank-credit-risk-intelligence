from datetime import date

import pandas as pd
import pytest

from ingest import fdic
from ingest.load import pg_type
from ingest.run import quarter_ends


def test_quarter_ends_stops_at_end_date():
    assert quarter_ends(2025, date(2025, 8, 1)) == ["20250331", "20250630"]
    assert len(quarter_ends(2015, date(2026, 12, 31))) == 48


def test_fetch_pages_until_total(monkeypatch):
    pages = {0: [{"data": {"CERT": 1}}, {"data": {"CERT": 2}}], 2: [{"data": {"CERT": 3}}]}

    def fake_get(endpoint, params, retries=4):
        return {"meta": {"total": 3}, "data": pages[params["offset"]]}

    monkeypatch.setattr(fdic, "_get", fake_get)
    df = fdic.fetch("financials", ["CERT"], "x", "CERT")
    assert df["CERT"].tolist() == [1, 2, 3]


def test_fetch_raises_when_rows_are_missing(monkeypatch):
    monkeypatch.setattr(fdic, "_get", lambda e, p, retries=4: {"meta": {"total": 5},
                                                              "data": [] if p["offset"] else [{"data": {"CERT": 1}}]})
    with pytest.raises(ValueError, match="API reports 5"):
        fdic.fetch("financials", ["CERT"], "x", "CERT")


def test_pg_types():
    assert pg_type(pd.Series([1, 2], dtype="Int64")) == "bigint"
    assert pg_type(pd.Series([1.5])) == "double precision"
    assert pg_type(pd.Series(["a"])) == "text"
