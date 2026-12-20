# Early-warning watchlist: rules and back-test

## The rules

Ten yes/no rules are evaluated for every bank in every quarter (`fact_watchlist`). The thresholds were fixed before the back-test was run and were **not tuned** to the failures. They come from supervisory guidance where one exists, and otherwise from screens that bank analysts commonly use.

| Rule | Breach when | Basis |
|---|---|---|
| Noncurrent loans | noncurrent loan rate > 3% | common troubled-bank screen; system rate is ~1% |
| Texas ratio | > 50% | Texas ratio (Cassidy); 100% is the classic failure zone, 50% gives earlier warning |
| Losses | net loss in this quarter and the previous one (previous filing within 100 days) | sustained losses erode capital (CAMELS "Earnings") |
| Capital | Tier 1 leverage < 8% | 3 points above the 5% "well capitalized" line in Prompt Corrective Action (12 CFR 324.403) |
| CRE concentration | > 300% of capital | 2006 interagency guidance on CRE concentrations (71 FR 74580) |
| Uninsured deposits | > 50% of deposits | run risk exposed in 2023 |
| Allowance coverage | allowance < noncurrent loans, while noncurrent > 1% | reserves smaller than the visible problem |
| Charge-offs | NCO rate above the size group's 90th percentile and above 0.5% | losses unusual for the bank's size |
| Margin squeeze | NIM down more than 0.5 point on the same quarter a year earlier | earnings pressure |
| Efficiency | efficiency ratio > 80% | costs absorbing most revenue |

`rule_hits` counts the breaches (0–10). A bank is "on the watchlist" when it breaks at least *k* rules. The report uses k = 3 by default and lets the user change it.

## Back-test (`rpt_watchlist_backtest`)

- **Failures:** the 41 FDIC-insured banks that failed from 2015 to November 2026 and filed a Call Report in 2015 or later. Four 2015 failures whose last filing was in 2014 are excluded.
- **Caught early:** the bank broke *k* or more rules on a filing made **2 to 8 quarters** before the quarter it failed. Two quarters is the minimum lead time for supervisory action; eight keeps the flag about this failure and not an unrelated past episode.
- **False alarm rate:** of bank-quarters *not* followed by a failure within four quarters, the share that were flagged. Only quarters whose next four quarters are known are counted.
- **Precision:** of flagged bank-quarters, the share followed by a failure within four quarters.

| Rules needed (k) | Failures caught early | Caught % | False alarm % | Precision % |
|---:|---:|---:|---:|---:|
| 1 | 39 of 41 | 95.1 | 53.59 | 0.10 |
| 2 | 37 of 41 | 90.2 | 21.35 | 0.23 |
| **3** | **33 of 41** | **80.5** | **7.28** | **0.63** |
| 4 | 31 of 41 | 75.6 | 2.43 | 1.73 |
| 5 | 28 of 41 | 68.3 | 0.90 | 4.36 |
| 6 | 27 of 41 | 65.9 | 0.36 | 9.11 |

**Reading it.** At 3 rules, four in five failures were flagged with time to act, while about 7 in 100 healthy bank-quarters were flagged. Precision is low at every threshold because failures are rare: about 120 failing bank-quarters among roughly 200,000. A watchlist is a queue for analyst review, not a failure prediction, and the threshold is a trade-off between missed failures and analyst workload.

## What the rules miss

Eight of the 41 failures were not flagged at 3+ rules 2–8 quarters ahead:

| Pattern | Banks | What the data showed |
|---|---|---|
| Suspected fraud or misconduct | Washington Federal Bank for Savings (2017), Enloe State Bank (2019), Heartland Tri-State Bank (2023), Santa Anna National Bank (2025) | 0 rules at the last filing. Public accounts of these failures point to fraud or misconduct, which filed ratios do not show until it is found. |
| Deposit run | First Republic Bank (2023) | Never more than 1 rule (margin squeeze). |
| Flagged too late | Edgebrook Bank (2015), First National Bank of Lindsay (2024), United Fidelity Bank (2026) | 3+ rules only on the last filing, one quarter before failure. |

**Silicon Valley Bank and Signature Bank count as caught, but only just.**
- SVB broke 3 rules from 2020 Q4 to 2021 Q2: capital under 8% as deposits poured in, uninsured deposits above 50%, and a falling margin. It then showed only 2 rules in the seven quarters before it failed.
- Signature broke 3–4 rules from 2021 Q2 to 2022 Q2, then 2.

The rules saw the fragile deposit base early, but the warning faded as the banks grew into their deposits, and the March 2023 runs happened within days. Quarter-end credit data cannot show a run. A deposit-flow or market-price signal would be needed, and none is available in this public dataset.

At their last filing, eight failures showed 2 rules or fewer, and 19 showed 6 or more.
