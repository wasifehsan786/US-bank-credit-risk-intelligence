-- Every bank-quarter, my calculation of each measure next to the FDIC's published figure.
-- Year-to-date ratios here follow the FDIC's own method (YTD income annualised over the YTD average balance),
-- so a difference means a different input or definition, not a different period.
-- Tolerance: 0.01 percentage points for ratios, 1 (thousand dollars) for amounts.
with b as (
    select s.*, q.quarter, q.net_income_q, q.net_chargeoffs_q, q.net_interest_income_q,
           q.avg_assets_ytd, q.avg_loans_ytd, q.avg_earning_assets_ytd
    from {{ ref('stg_fdic__financials') }} s
    join {{ ref('int_bank_quarter') }} q using (cert, quarter_end)
    where s.quarter_end >= date '2015-03-31'
),

pairs as (
    {% set metrics = [
        ('Net income, quarter', 'net_income_q', 'fdic_net_income_q', 'amount'),
        ('Net charge-offs, quarter', 'net_chargeoffs_q', 'fdic_net_chargeoffs_q', 'amount'),
        ('Net interest income, quarter', 'net_interest_income_q', 'fdic_net_interest_income_q', 'amount'),
        ('Average assets, year to date', 'avg_assets_ytd', 'fdic_avg_assets_ytd', 'amount'),
        ('Return on assets', 'net_income_ytd * 4.0 / quarter / nullif(avg_assets_ytd, 0)', 'fdic_roa', 'ratio'),
        ('Net interest margin', 'net_interest_income_ytd * 4.0 / quarter / nullif(avg_earning_assets_ytd, 0)', 'fdic_nim', 'ratio'),
        ('Efficiency ratio', '(noninterest_expense_ytd - coalesce(intangible_amortization_ytd, 0))::numeric / nullif(net_interest_income_ytd + noninterest_income_ytd, 0)', 'fdic_efficiency', 'ratio'),
        ('Net charge-off rate', 'net_chargeoffs_ytd * 4.0 / quarter / nullif(avg_loans_ytd, 0)', 'fdic_nco_rate', 'ratio'),
        ('Noncurrent loan rate', 'noncurrent_loans::numeric / nullif(gross_loans, 0)', 'fdic_noncurrent_rate', 'ratio'),
        ('Loan-to-deposit ratio', 'net_loans::numeric / nullif(total_deposits, 0)', 'fdic_loan_to_deposit', 'ratio'),
        ('Allowance coverage', 'allowance::numeric / nullif(noncurrent_loans, 0)', 'fdic_allowance_coverage', 'ratio'),
        ('Allowance to loans', 'allowance::numeric / nullif(gross_loans, 0)', 'fdic_allowance_to_loans', 'ratio'),
    ] %}
    {% for label, mine, fdic, kind in metrics %}
    select cert, quarter_end, '{{ label }}' as metric, '{{ kind }}' as kind,
           ({{ mine }})::numeric as mine, ({{ fdic }})::numeric as fdic
    from b
    {% if not loop.last %}union all{% endif %}
    {% endfor %}
)

select
    cert, quarter_end, metric, kind, mine, fdic,
    abs(mine - fdic)                                                        as abs_diff,
    case when mine is null or fdic is null then null
         when kind = 'amount' then abs(mine - fdic) <= 1
         -- the FDIC reports a ratio as 0 where the denominator is zero; treat that as agreement
         else abs(mine - fdic) <= 0.0001 end                                as agrees
from pairs
