"""Export the dbt marts the Power BI report reads into data/marts (Parquet).

    PGHOST=localhost PGUSER=postgres PGDATABASE=bank_risk python -m ingest.export
"""

from __future__ import annotations

from pathlib import Path

import os

import pandas as pd
import psycopg

MARTS = Path(os.environ.get("MARTS_DIR", Path(__file__).resolve().parents[1] / "data" / "marts"))

TABLES = {
    "dim_bank": "select * from marts.dim_bank",
    "dim_quarter": "select * from marts.dim_quarter",
    "dim_peer_group": "select peer_group_id, peer_group from marts.dim_peer_group",
    "dim_loan_category": "select * from marts.dim_loan_category",
    "fact_bank_quarter": """
        select bank_key, cert, quarter_end, peer_group_id, total_assets, gross_loans, total_deposits,
               uninsured_deposits, total_equity, tier1_capital, allowance, noncurrent_loans, cre_loans,
               past_due_30_89, net_income_q, net_interest_income_q, net_chargeoffs_q,
               avg_assets_q, avg_loans_q, avg_earning_assets_q,
               nco_rate, noncurrent_rate, texas_ratio, roa, nim, efficiency_ratio, tier1_leverage,
               loan_to_deposit, cre_concentration, uninsured_share, allowance_coverage, early_delinquency_rate
        from marts.fact_bank_quarter""",
    "fact_loan_quality": """
        select l.cert, l.quarter_end, f.peer_group_id, l.category_code, l.balance, l.noncurrent,
               l.net_chargeoffs_q, l.avg_balance_q
        from marts.fact_loan_quality l
        join marts.fact_bank_quarter f using (cert, quarter_end)""",
    "fact_watchlist": "select * from marts.fact_watchlist",
    "fact_failure": "select * from marts.fact_failure",
    "peer_percentiles": "select * from reports.rpt_peer_percentiles",
    "failure_signals": "select * from reports.rpt_failure_signals",
    "watchlist_backtest": "select * from reports.rpt_watchlist_backtest",
    "reconciliation_summary": "select * from reports.rpt_reconciliation_summary",
}


def main() -> None:
    MARTS.mkdir(parents=True, exist_ok=True)
    with psycopg.connect() as conn:
        for name, sql in TABLES.items():
            with conn.cursor() as cur:
                cur.execute(sql)
                df = pd.DataFrame(cur.fetchall(), columns=[d.name for d in cur.description])
            for c in df.columns:
                if df[c].dtype == object and df[c].map(type).astype(str).str.contains("Decimal").any():
                    df[c] = pd.to_numeric(df[c])
                if df[c].dtype.kind == "f":
                    # ratios keep 6 decimals (0.0001%); averages of whole-thousand amounts keep 1
                    df[c] = df[c].round(1 if c.startswith("avg_") else 6)
            df = df.sort_values(list(df.columns), ignore_index=True)
            df.to_parquet(MARTS / f"{name}.parquet", compression="zstd", index=False)
            print(f"{name}: {len(df):,} rows")


if __name__ == "__main__":
    main()
