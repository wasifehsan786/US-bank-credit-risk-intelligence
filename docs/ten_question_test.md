# Ten-question test

| # | Question | Answer for this project |
|---|---|---|
| 1 | What real problem does it solve? | Spotting weak US banks early from public quarterly filings, before losses reach depositors, counterparties or the deposit insurance fund |
| 2 | Who is the stakeholder? | A credit risk committee managing exposures to other banks (correspondent lending, deposits placed, counterparty limits), or a surveillance analyst at a supervisor |
| 3 | What decision does it change? | Which banks go on the quarterly review list, at what rule threshold, and which need an extra liquidity check |
| 4 | What data, and is it real? | Real FDIC Call Reports for every insured bank, 2015–2026 (244,615 bank-quarters, 1.7M loan-category rows), plus the FDIC failed-bank list (45 failures). Nothing synthetic. |
| 5 | How is data quality handled? | Row-count checks against the API, dbt tests on keys and ranges, an accounting identity checked on every row, and 53 implausible uninsured-deposit filings excluded and documented ([data_quality.md](data_quality.md)) |
| 6 | What analysis was done? | 11 KPIs rebuilt from raw fields, reconciled to the FDIC's own ratios (99.57%–100%), size-group percentile bands, a 10-rule watchlist, a back-test on 41 failures, and a loan-category breakdown |
| 7 | What is the evidence? | At 3+ rules, 33 of 41 failures (80.5%) were flagged 2–8 quarters ahead, with 7.28% false alarms. Full threshold table in [watchlist_rules.md](watchlist_rules.md). |
| 8 | What is the solution? | A Power BI report (7 pages: system view, credit quality, earnings and capital, peer benchmark, watchlist grid, states, per-bank credit file) and a [committee memo](credit_committee_memo.md) recommending the 3+ threshold and a liquidity add-on |
| 9 | How would success be measured? | Each quarter: banks flagged, review hours, and whether each new failure was on the list 2–8 quarters earlier. The back-test is re-run yearly with a 75% detection floor. |
| 10 | How is it communicated? | Answer-first README, committee memo, dashboard with minimal text, and documented definitions. Limitations are stated (runs and fraud are not visible). |

**Not claimed:** no failure was "prevented", and no result here was simulated. The back-test measures how the rules would have performed on past filings.
