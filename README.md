# US Bank Credit Risk Intelligence

**Which US banks should a credit committee look at this quarter, and would that list have caught the banks that failed?**

Using the Call Reports of every FDIC-insured bank from 2015 to 2026:

- **System credit is stable but commercial real estate is not.**
  - Noncurrent loans are 0.93% of loans and net charge-offs 0.54%.
  - The CRE noncurrent rate has nearly tripled since 2019: from 0.42% to 1.19%.
  - Multifamily has gone from 0.11% to 1.44%.
- **279 banks ($481B of assets) break 3 or more of 10 early-warning rules in 2026 Q3.**
- **At that threshold, 33 of the 41 failures since 2015 (80.5%) were flagged 2–8 quarters before failing, with 7.3% false alarms.**
- **What it misses:**
  - First Republic never showed more than one warning sign.
  - Silicon Valley Bank and Signature were flagged in 2021, then dropped below the line before their 2023 runs.
  - Four fraud-linked failures showed nothing.
  - A quarterly credit screen needs a separate liquidity check.

Recommendation and options: [credit committee memo](docs/credit_committee_memo.md).

![Overview](docs/images/1_overview.jpg)

## The report

| | |
|---|---|
| ![Watchlist](docs/images/5_watchlist.jpg) | ![Credit file](docs/images/6_credit_file.jpg) |
| **Watchlist.** Banks breaking 3+ rules this quarter and which rules each breaks, plus every failure since 2015 with its rules at the last filing | **Credit file (drill-through).** One bank against its size group, its loan book, and its last eight filings rule by rule. Shown: Nano Banc, failed September 2026. |
| ![Peer benchmark](docs/images/4_peer_benchmark.jpg) | ![Credit quality](docs/images/2_credit_quality.jpg) |
| **Peer benchmark.** Any bank's measure against its size group's 10th–90th percentile bands since 2015, and its percentile on every KPI | **Credit quality.** Noncurrent and charge-off rates by loan category, and how each group has moved since 2015 |
| ![Earnings and capital](docs/images/3_earnings_capital.jpg) | |
| **Earnings & capital.** Return on assets, margin, efficiency and leverage for the median bank in each size group | |

## What was built

| Step | Detail |
|---|---|
| Ingest | FDIC BankFind API (public, no key): 251,202 bank-quarters, 45 failures, 6,516 institutions. Row counts checked against the API total. |
| Warehouse | PostgreSQL 16 + dbt: staging → intermediate → star schema → reports. 53 models and tests. |
| KPIs | 11 credit-risk ratios rebuilt from raw fields ([definitions](docs/kpi_definitions.md)) |
| Reconciliation | Every bank-quarter compared with the FDIC's own ratios: 99.57%–100% agree, with every gap explained ([details](docs/reconciliation.md)) |
| Bank history | Type 2 dimension: 7,886 versions of 6,691 banks (name, state, charter and regulator changes) |
| Peer bands | 10th–90th percentiles of every KPI by quarter and size group |
| Watchlist | 10 rules from supervisory guidance and common screens, not tuned to the outcome, back-tested on 41 failures ([rules and back-test](docs/watchlist_rules.md)) |
| Report | Power BI, 6 pages: Overview · Credit quality · Earnings & capital · Peer benchmark · Watchlist · Credit file (drill-through) |
| CI | GitHub Actions starts PostgreSQL, runs the tests, rebuilds the warehouse from the raw files and checks the report tables match |

## Back-test

| Rules needed | Failures caught 2–8 quarters early | False alarm rate |
|---:|---:|---:|
| 2+ | 90.2% | 21.35% |
| **3+** | **80.5%** | **7.28%** |
| 4+ | 75.6% | 2.43% |
| 5+ | 68.3% | 0.90% |

## Run it

```bash
pip install -r requirements.txt
python -m ingest.run          # optional: download again from the FDIC (data/raw is committed)
export PGHOST=localhost PGUSER=postgres PGDATABASE=bank_risk
python -m ingest.load         # raw files → PostgreSQL
cd warehouse && dbt build --profiles-dir . && cd ..
python -m ingest.export       # marts → data/marts for Power BI
python -m pytest -q
```

Open `powerbi/Bank_Credit_Risk.pbip` in Power BI Desktop. It reads `data/marts` from this repository, so no database is needed to view it.

## Repository

```
ingest/      FDIC API client, download, PostgreSQL loader, mart export
warehouse/   dbt project: staging, intermediate, marts, reports, tests
data/raw     FDIC extract (Parquet per year, CSV)
data/marts   tables the report reads
powerbi/     Power BI project (PBIP)
tests/       unit and data tests
docs/        definitions, reconciliation, rules and back-test, data quality, model, memo, interview notes
```

More: [data model](docs/data_model.md) · [data quality](docs/data_quality.md) · [ten-question test](docs/ten_question_test.md) · [interview notes](docs/interview_notes.md)

## Limits

- This is a screen built from public data, not a supervisory rating. CAMELS ratings are confidential.
- Call Reports are quarter-end snapshots: runs inside a quarter and undiscovered fraud do not show.
- With 41 failures, one failure moves detection by about 2.4 points.

Data: FDIC BankFind Suite (public domain).
