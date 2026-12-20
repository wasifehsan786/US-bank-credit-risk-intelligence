# KPI definitions

All amounts in the FDIC data are in thousands of US dollars. Income and charge-offs are reported year to date, so the warehouse turns them into quarterly flows first: the quarter's flow is this filing minus the previous filing in the same year (Q1 is taken as reported). If the previous filing is missing, the flow is left empty instead of being guessed.

"Annualised" means the quarterly flow × 4. "Average" means the average of this quarter-end and the previous quarter-end balance.

| # | KPI | Formula | FDIC field(s) | Higher means |
|---|---|---|---|---|
| 1 | Net charge-off rate | net charge-offs in the quarter × 4 ÷ average loans | NTLNLS, LNLSGR | worse |
| 2 | Noncurrent loan rate | (loans 90+ days past due + nonaccrual loans) ÷ gross loans | P9LNLS, NALNLS, LNLSGR | worse |
| 3 | Texas ratio | (nonaccrual + 90+ days past due + other real estate owned) ÷ (equity − intangibles + allowance) | NALNLS, P9LNLS, ORE, EQTOT, INTAN, LNATRES | worse |
| 4 | Return on assets | net income in the quarter × 4 ÷ average assets | NETINC, ASSET | better |
| 5 | Net interest margin | net interest income in the quarter × 4 ÷ average earning assets | NIM, ERNAST | better |
| 6 | Efficiency ratio | (non-interest expense − amortisation of intangibles) ÷ (net interest income + non-interest income) | NONIX, EAMINTAN, NIM, NONII | worse |
| 7 | Tier 1 leverage | Tier 1 capital ÷ average assets for leverage purposes, as filed | RBC1AAJ | better |
| 8 | Loan-to-deposit | net loans ÷ deposits | LNLSNET, DEP | higher = less liquid |
| 9 | CRE concentration | (construction + multifamily + other non-farm non-residential loans) ÷ (Tier 1 capital + allowance) | LNRECONS, LNREMULT, LNRENROT, RBCT1J, LNATRES | worse |
| 10 | Uninsured deposit share | estimated uninsured deposits ÷ deposits | DEPUNINS, DEP | worse (run risk) |
| 11 | Allowance coverage | allowance for credit losses ÷ noncurrent loans | LNATRES, NCLNLS | better |
| – | Early delinquency (supporting) | loans 30–89 days past due ÷ gross loans | P3LNLS, LNLSGR | worse |

## Notes

- **Bank level vs system level.** The `fact_bank_quarter` columns are each bank's own ratio. On the report, system-wide figures are ratios of sums (for example, total noncurrent loans ÷ total loans across all banks), so a large bank weighs more than a small one. Size-group figures labelled "median bank" come from `rpt_peer_percentiles`, where every bank counts once.
- **Size groups.** Total assets in the quarter: under $1B, $1B–$10B, $10B–$100B, over $100B. A bank can move between groups over time.
- **CRE concentration denominator.** The 2006 interagency guidance uses total risk-based capital. The Call Report fields available here give Tier 1 capital plus the allowance, which is the usual public-data approximation. Treat the ratio as close to, not the same as, the supervisory figure.
- **Uninsured share** is left empty when the filed uninsured figure is negative or larger than total deposits (see [data_quality.md](data_quality.md)).
- **Efficiency ratio** excludes amortisation and impairment of intangibles, matching the FDIC's own definition. Without that adjustment only 77% of bank-quarters matched the FDIC; with it, 99.97% do (see [reconciliation.md](reconciliation.md)).
