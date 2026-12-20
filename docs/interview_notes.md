# Interview notes: defending the project

## The 30-second version

I rebuilt the core credit-risk ratios for every FDIC-insured bank from raw Call Report fields, 2015–2026, in PostgreSQL and dbt. I checked them against the FDIC's own published ratios on all 245,000 bank-quarters: 99.57% to 100% agree, and I traced every gap to a cause. On top of that I built a ten-rule early-warning watchlist and back-tested it on the 41 failures since 2015. At three rules it flags 80% of failures two to eight quarters ahead, with 7% false alarms. It misses deposit runs and fraud, and the documentation says so.

## Questions to expect

**Why recompute ratios the FDIC already publishes?**
To prove the pipeline is right before building anything on it. The reconciliation also found a definitional detail I would otherwise have got wrong: the FDIC's efficiency ratio removes amortisation of intangibles. That moved agreement from 77% to 99.97%.

**Why do 0.2–0.4% of rows still differ?**
Mergers. The FDIC merger-adjusts its quarterly income; I derive quarters from year-to-date totals. 61.5% of mismatched rows show assets jumping more than 10% in the quarter, against 4.5% of matched rows. Average assets also need the prior December, which new banks don't have (252 rows).

**Weren't the thresholds fitted to the failures?**
No. They were set from guidance and common screens before the back-test ran: 300% CRE is the 2006 interagency guidance, 8% leverage sits above the 5% PCA "well capitalized" line, Texas ratio 50%, and so on. The back-test only reports how they perform, and I show all thresholds from 1 to 6, not just the best one.

**Precision is under 1%. Isn't that useless?**
Failures are rare: about 120 failing bank-quarters in roughly 200,000. Any screen has low precision at that base rate. The right comparison is the review workload: 3+ rules is about 280 banks a quarter instead of 4,300. It's a queue for analysts, not a prediction.

**What about SVB?**
It was flagged at 3 rules in 2021: capital under 8%, more than 50% uninsured deposits, and a falling margin. It then dropped to 2 rules for the seven quarters before failing. The screen saw the fragile funding; a quarterly credit screen can't see a two-day run. That's why the memo recommends a separate liquidity check for high-uninsured banks.

**Why dbt and PostgreSQL rather than one Python notebook?**
Tests and lineage. Every model has keys and range tests. CI rebuilds the whole warehouse from the raw extract on every push and fails if the Power BI tables drift from it.

**How does the bank history work?**
`dim_bank` is a type 2 dimension built from the filings themselves. A new version starts whenever name, state, charter class or regulator changes (gaps-and-islands with window functions): 7,886 versions for 6,691 banks.

**How are the peer bands made?**
`rpt_peer_percentiles` computes the 10th to 90th percentiles of each KPI by quarter and size group, where every bank counts once. The fan chart puts the chosen bank's line over its own size group's bands.

**What would you add next?**
- Monthly deposit data or market prices for listed banks, to catch liquidity stress between filings.
- A logistic model trained on the rule flags, compared honestly with the simple count. It would only be kept if it beat the count out of sample.
- Holding-company consolidation, to look at groups rather than individual charters.

## Numbers to know

| | |
|---|---|
| Bank-quarters | 244,615 (2015 Q1 – 2026 Q3) |
| Banks | 6,496 in 2015 Q1 → 4,284 in 2026 Q3 |
| Failures | 45 since 2015; 41 with filings in range |
| Reconciliation | 99.57% – 100% across 12 measures |
| Back-test at 3+ rules | 80.5% caught early, 7.28% false alarms |
| Flagged now (2026 Q3) | 279 banks, $481B assets |
| CRE noncurrent | 0.42% (2019 Q4) → 1.19% (2026 Q3) |
