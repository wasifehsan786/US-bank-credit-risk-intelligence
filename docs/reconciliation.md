# Reconciliation against the FDIC's published ratios

Every KPI that the FDIC also publishes was recomputed from the raw Call Report fields and compared with the FDIC's own figure, for **every bank and every quarter** from 2015 Q1 to 2026 Q3. This is done by `rpt_reconciliation` (one row per bank, quarter and measure: 2.9 million comparisons) and summarised in `rpt_reconciliation_summary`.

Tolerance: 0.0001 for ratios (0.01 percentage point) and $1 thousand for amounts.

| Measure | Compared | Agree | Agree % | Median gap when different |
|---|---:|---:|---:|---:|
| Noncurrent loan rate | 240,325 | 240,325 | 100.00 | – |
| Loan-to-deposit ratio | 242,080 | 242,080 | 100.00 | – |
| Allowance coverage | 212,702 | 212,702 | 100.00 | – |
| Allowance to loans | 239,531 | 239,531 | 100.00 | – |
| Efficiency ratio | 243,791 | 243,729 | 99.97 | – |
| Net charge-off rate | 239,413 | 239,042 | 99.85 | 0.03 pt |
| Net charge-offs, quarter | 243,736 | 243,335 | 99.84 | $38k |
| Net income, quarter | 243,736 | 243,176 | 99.77 | $685k |
| Net interest income, quarter | 243,736 | 243,175 | 99.77 | $2.4m |
| Return on assets | 243,564 | 242,554 | 99.59 | 0.12 pt |
| Net interest margin | 243,270 | 242,227 | 99.57 | 0.42 pt |
| Average assets, year to date | 244,363 | 243,301 | 99.57 | $82.9m |

CI fails if any measure drops below 99.5% (`tests/test_data.py`).

## Why the remaining rows differ

Each gap was traced to a cause before it was accepted:

1. **Mergers (quarterly income).** For a bank that absorbed another during the year, the FDIC's quarterly figures (NETINCQ, NTLNLSQ, …) are merger-adjusted. This project derives the quarter from year-to-date totals, so the quarter of the merger differs. Of the mismatched rows, 61.5% show total assets jumping by more than 10% in the quarter, against 4.5% of matched rows.
2. **Average assets (ASSET5).** The FDIC averages the prior December and every quarter-end of the current year: (Dec + Q1 + … + Qn) ÷ (n + 1). This needs the prior December, which is why 2014 Q4 is downloaded as a base quarter. The 252 bank-quarters with no prior December (new banks) cannot match and are counted in "missing".
3. **Efficiency ratio.** The first build matched only 77.1%. Comparing the residuals showed that the FDIC removes amortisation and impairment of intangibles (EAMINTAN) from expenses. After adding that field for all quarters, agreement rose to 99.97%.
4. **ROA and NIM** inherit the merger effect in their numerators and the averaging method in their denominators. Gaps are concentrated in the same merger quarters.

## Change from the original plan

The plan was to reconcile 20 banks against the FFIEC's Uniform Bank Performance Report (UBPR). The FDIC API turned out to publish its own computed ratios for every bank and quarter. That allowed a check across all ~245,000 bank-quarters instead of 20 banks, which is a stronger test, and the UBPR step was dropped.
