# Memo: US bank credit risk, 2026 Q3

**To:** Credit risk committee (counterparty and correspondent-bank exposures)
**From:** Wasif Ehsan, credit risk analytics
**Data:** FDIC Call Reports for every insured bank, 2015 Q1 – 2026 Q3; FDIC failed-bank list to November 2026

## Decision requested

Adopt the ten-rule watchlist as the quarterly review queue for bank counterparties, at **3 or more rules**, and add a separate liquidity check for banks with a high share of uninsured deposits.

## What the data shows

1. **System credit is stable.**
   - Noncurrent loans are 0.93% of loans (0.95% a year earlier).
   - Net charge-offs are 0.54% annualised (0.61%).
   - Return on assets is 1.28%.
   - Total assets of the 4,284 reporting banks: $27.0 trillion.
2. **Commercial real estate has worsened steadily since 2019.**
   - The CRE noncurrent rate rose from 0.42% (2019 Q4) to 1.19% (2026 Q3).
   - Multifamily rose from 0.11% to 1.44%, and is still climbing: 1.09% a year ago.
   - Non-farm non-residential (offices, retail, industrial) rose from 0.51% to 1.15%.
   - Charge-offs on these loans remain low (multifamily 0.37%), so losses may still be ahead.
3. **279 banks (6.5%) break 3 or more rules, holding $481 billion of assets.**
   - 225 of them have under $1 billion of assets; six have $10–100 billion.
   - The most common breaches are reserves below noncurrent loans (219 banks), efficiency above 80% (163) and noncurrent loans above 3% (161).
4. **The rules work on credit failures, not on runs.**
   - Of 41 failures since 2015, 33 (80.5%) broke 3+ rules 2–8 quarters before failing.
   - At that threshold, 7.3% of bank-quarters with no failure in the following year were also flagged.
   - First Republic never broke more than 1 rule.
   - Silicon Valley Bank and Signature broke 3+ rules in 2021, then only 2 in the year before their 2023 runs.
   - Four failures linked to suspected fraud showed nothing at all.

## Options

| Threshold | Banks to review now | Failures caught early (back-test) | False alarms |
|---|---:|---:|---:|
| 2+ rules | 754 | 90.2% | 21.35% |
| **3+ rules (recommended)** | **279** | **80.5%** | **7.28%** |
| 4+ rules | 91 | 75.6% | 2.43% |

3+ rules keeps the queue to roughly 280 banks a quarter while still catching four in five failures early. Going to 4+ cuts the queue to 91 banks but misses two more failures in the back-test; going to 2+ nearly triples it.

## Recommended actions

1. Review the 3+ list each quarter, largest exposures first. Use the Credit file page for each bank's eight-quarter rule history and its position against its size group.
2. For any counterparty with uninsured deposits above 50%, add a monthly liquidity check (deposit trend, borrowing capacity) outside the Call Report, because the screen cannot see a run.
3. Put banks with CRE above 300% of capital **and** a rising multifamily noncurrent rate on enhanced monitoring.

## How we will know it works

Each quarter, record:
- the number of banks flagged
- the analyst hours spent on the queue
- for every new failure, whether it was on the list 2–8 quarters earlier

Re-run the back-test yearly. If detection drops below 75% or the queue grows beyond review capacity, revisit the threshold.

## Limits

This is a screen built from public data, not a supervisory rating. CAMELS ratings and examination findings are confidential. Thresholds come from guidance and common practice and were not tuned to the failures. With only 41 failures, a single failure moves detection by about 2.4 points.
