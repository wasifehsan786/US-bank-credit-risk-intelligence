-- One row per bank, quarter and loan category (2015 Q1 onwards). Amounts in thousands of dollars.
select
    l.cert,
    l.quarter_end,
    l.category_code,
    l.balance,
    l.past_due_30_89,
    l.past_due_90_plus,
    l.nonaccrual,
    l.noncurrent,
    l.net_chargeoffs_q,
    l.avg_balance_q,
    {{ safe_divide('l.noncurrent', 'l.balance') }}                  as noncurrent_rate,
    {{ safe_divide('l.net_chargeoffs_q * 4', 'l.avg_balance_q') }}  as nco_rate
from {{ ref('int_loan_quality') }} l
where l.quarter_end >= date '2015-03-31'
  and l.balance > 0
