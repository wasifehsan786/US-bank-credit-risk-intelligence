-- Noncurrent loans must equal 90+ days past due plus nonaccrual loans on every filing.
select cert, quarter_end, noncurrent_loans, past_due_90_plus, nonaccrual_loans
from {{ ref('stg_fdic__financials') }}
where abs(noncurrent_loans - (past_due_90_plus + nonaccrual_loans)) > 1
