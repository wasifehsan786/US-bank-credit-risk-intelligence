"""Small client for the FDIC BankFind API (https://api.fdic.gov/banks, public, no key)."""

from __future__ import annotations

import time

import pandas as pd
import requests

BASE = "https://api.fdic.gov/banks"
PAGE = 10_000


def _get(endpoint: str, params: dict, retries: int = 4) -> dict:
    for attempt in range(retries):
        try:
            r = requests.get(f"{BASE}/{endpoint}", params=params, timeout=120)
            r.raise_for_status()
            return r.json()
        except (requests.RequestException, ValueError):
            if attempt == retries - 1:
                raise
            time.sleep(2 ** attempt)
    raise RuntimeError("unreachable")


def fetch(endpoint: str, fields: list[str], filters: str, sort_by: str) -> pd.DataFrame:
    """Page through an endpoint and return one DataFrame; checks the row count against the API total."""
    rows, offset, total = [], 0, None
    while total is None or offset < total:
        payload = _get(endpoint, {"filters": filters, "fields": ",".join(fields), "limit": PAGE,
                                  "offset": offset, "sort_by": sort_by, "sort_order": "ASC"})
        total = payload["meta"]["total"]
        batch = [item["data"] for item in payload["data"]]
        if not batch:
            break
        rows.extend(batch)
        offset += len(batch)
    df = pd.DataFrame(rows)
    if len(df) != total:
        raise ValueError(f"{endpoint}: got {len(df)} rows, API reports {total}")
    return df.reindex(columns=[f for f in fields if f in df.columns] + [c for c in df.columns if c not in fields])
