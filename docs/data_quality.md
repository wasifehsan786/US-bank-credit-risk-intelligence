# Data quality

## Source

- **FDIC BankFind Suite API** (`api.fdic.gov/banks`). Public domain, no key. Three endpoints are used:
  - `financials`: Call Report fields, one row per bank per quarter
  - `failures`: failed banks with failure date, assets, deposits and estimated loss to the Deposit Insurance Fund
  - `institutions`: name, state, charter, regulator, holding company and status
- **Coverage:** 2014 Q4 (base quarter only) to 2026 Q3. That is 251,202 raw bank-quarters, of which 244,615 are from 2015 onwards: 6,496 banks in 2015 Q1 falling to 4,284 in 2026 Q3. 45 failures from 2015 to November 2026.
- **Refresh:** `python -m ingest.run` downloads everything again. It checks each response's row count against the API's own total and stops if they differ.

## Checks that run on every build

| Check | Where | Result |
|---|---|---|
| One row per bank per quarter | dbt `unique_combination` on staging and marts; `tests/test_data.py` | pass |
| Noncurrent loans = 90+ days past due + nonaccrual, every row | `tests/assert_noncurrent_equals_components.sql`, `tests/test_data.py` | pass on all 251,202 rows |
| All 48 quarters present | `tests/test_data.py` | pass |
| Every fact row links to a bank, quarter and size group | dbt `relationships` tests | pass |
| Noncurrent rate and uninsured share between 0 and 1 | dbt `value_between` | pass after the exclusion below |
| KPIs match the FDIC's own ratios | `rpt_reconciliation_summary`, CI threshold 99.5% | 99.57%–100% ([reconciliation.md](reconciliation.md)) |
| Power BI tables match a fresh build of the warehouse | `tests/compare_marts.py` in CI | pass |

## Known exceptions (kept, documented, not silently fixed)

| Issue | Rows | Treatment |
|---|---:|---|
| Uninsured deposits larger than total deposits (48 filings) or negative (5 filings), across 10 banks | 53 | Uninsured share set to empty for those filings. They are left out of the uninsured rule and the system-wide uninsured share. The raw amount is kept. |
| No prior-December filing (new banks), so the FDIC's average-assets method cannot be reproduced | 252 | Average-assets comparison reported as missing for those rows |
| No previous filing in the same year, so the quarter's income flow cannot be derived | 80 | Quarterly flows left empty. Ratios needing them are empty too. |
| Merger-adjusted quarterly income at the FDIC vs year-to-date differencing here | ~560 | Accepted difference. Explained in [reconciliation.md](reconciliation.md). |
| Four 2015 failures whose last Call Report was in 2014 | 4 banks | Excluded from the back-test (`has_call_report_data = false`) |
| Bank names, states and regulators change over time | 7,886 versions of 6,691 banks | Kept as history in `dim_bank` (type 2: `valid_from` / `valid_to`). The report shows the current name. |

## What the data cannot tell you

- Call Reports are quarter-end snapshots. A deposit run inside a quarter (as in March 2023) is invisible until the next filing, by which time the bank may be gone.
- Uninsured deposits are the bank's own estimate.
- Fraud does not show in filed figures until it is discovered (see [watchlist_rules.md](watchlist_rules.md)).
- CAMELS ratings and examination findings are confidential and not part of this data. The watchlist is a public-data screen, not a supervisory rating.
