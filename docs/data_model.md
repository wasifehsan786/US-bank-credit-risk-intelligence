# Data model

```mermaid
flowchart LR
    api["FDIC BankFind API<br/>financials · failures · institutions"] --> raw["data/raw<br/>Parquet per year + CSV"]
    raw -->|ingest.load| pg[("PostgreSQL 16<br/>schema raw")]
    pg --> stg["staging (views)<br/>readable names, ratios ÷ 100"]
    stg --> int["intermediate<br/>quarterly flows, averages,<br/>bank history, loan unpivot"]
    int --> marts["marts (star schema)"]
    marts --> rpt["reports<br/>reconciliation · percentiles ·<br/>back-test · failure signals"]
    marts -->|ingest.export| pq["data/marts (Parquet)"]
    rpt -->|ingest.export| pq
    pq --> pbi["Power BI report<br/>powerbi/Bank_Credit_Risk.pbip"]
```

## Star schema (`marts`)

```mermaid
erDiagram
    dim_bank ||--o{ fact_bank_quarter : "bank_key"
    dim_quarter ||--o{ fact_bank_quarter : "quarter_end"
    dim_peer_group ||--o{ fact_bank_quarter : "peer_group_id"
    dim_bank ||--o{ fact_loan_quality : "cert"
    dim_quarter ||--o{ fact_loan_quality : "quarter_end"
    dim_loan_category ||--o{ fact_loan_quality : "category_code"
    dim_bank ||--o{ fact_watchlist : "bank_key"
    dim_quarter ||--o{ fact_watchlist : "quarter_end"
    dim_bank ||--o| fact_failure : "cert"
```

| Table | Grain | Rows | Notes |
|---|---|---:|---|
| `dim_bank` | bank × version | 7,886 | Type 2 history of name, state, charter and regulator. Built from the filings with gaps-and-islands. `bank_key` = md5(cert, version). |
| `dim_quarter` | quarter | 47 | 2015 Q1 – 2026 Q3 |
| `dim_peer_group` | size group | 4 | by total assets in the quarter |
| `dim_loan_category` | loan category | 8 | construction, non-farm non-residential, multifamily, 1–4 family, farmland, C&I, consumer, agricultural |
| `fact_bank_quarter` | bank × quarter | 244,615 | balances, quarterly flows, averages and the 11 KPIs |
| `fact_loan_quality` | bank × quarter × category | 1,718,489 | balance, noncurrent loans, quarterly charge-offs |
| `fact_watchlist` | bank × quarter | 244,615 | the 10 rule flags and `rule_hits` |
| `fact_failure` | failed bank | 45 | assets, deposits, estimated loss, loss rate, last filing |

## Reports (`reports`)

| Table | What it answers |
|---|---|
| `rpt_reconciliation` / `_summary` | Do my KPIs match the FDIC's published figures? |
| `rpt_peer_percentiles` | 10th / 25th / 50th / 75th / 90th percentile of each KPI by quarter and size group (0 = all banks) |
| `rpt_watchlist_backtest` | How many failures each rule threshold catches, and at what false-alarm cost |
| `rpt_failure_signals` | For each failed bank: rules at the last filing, and how early it was first flagged |

## Power BI model

The report reads the Parquet files in `data/marts` straight from GitHub (the `MartsUrl` parameter), so it refreshes without a database.

- **Relationships:** single-direction, many-to-one, from facts to `Banks` (current version, by `cert`), `Quarters`, `PeerGroups` and `Categories`.
- **Helper tables:** `KPIs`, `Rules`, `Threshold` and `PeerBands` are small calculated tables that drive the measure picker, the watchlist grid and the size-group charts.
- **Measures:** all 183 measures are in `_Measures`, in display folders.
