-- One row per bank and quarter (2015 Q1 onwards): balances, quarterly flows and the KPIs.
-- KPIs are fractions (0.012 = 1.2%). Income-based ratios are annualised quarterly figures (x 4).
-- Definitions are documented in docs/kpi_definitions.md.
with q as (
    select s.*,
           b.net_income_q, b.net_interest_income_q, b.noninterest_income_q, b.noninterest_expense_q,
           b.intangible_amortization_q, b.net_chargeoffs_q, b.avg_assets_q, b.avg_loans_q, b.avg_earning_assets_q
    from {{ ref('stg_fdic__financials') }} s
    join {{ ref('int_bank_quarter') }} b using (cert, quarter_end)
    where s.quarter_end >= date '2015-03-31'
)

select
    v.bank_key,
    q.cert,
    q.quarter_end,
    pg.peer_group_id,

    -- balances (thousands of dollars)
    q.total_assets, q.gross_loans, q.net_loans, q.allowance, q.total_deposits, q.uninsured_deposits,
    q.total_equity, q.intangible_assets, q.tier1_capital, q.earning_assets, q.other_real_estate_owned,
    q.noncurrent_loans, q.nonaccrual_loans, q.past_due_30_89, q.past_due_90_plus,
    q.construction_loans + q.multifamily_loans + q.other_nonfarm_nonres_loans as cre_loans,

    -- quarterly flows (thousands of dollars)
    q.net_income_q, q.net_interest_income_q, q.noninterest_income_q, q.noninterest_expense_q, q.net_chargeoffs_q,
    q.avg_assets_q, q.avg_loans_q, q.avg_earning_assets_q,

    -- KPIs
    {{ safe_divide('q.net_chargeoffs_q * 4', 'q.avg_loans_q') }}                        as nco_rate,
    {{ safe_divide('q.noncurrent_loans', 'q.gross_loans') }}                           as noncurrent_rate,
    {{ safe_divide('q.nonaccrual_loans + q.past_due_90_plus + q.other_real_estate_owned',
                   'q.total_equity - q.intangible_assets + q.allowance') }}           as texas_ratio,
    {{ safe_divide('q.net_income_q * 4', 'q.avg_assets_q') }}                          as roa,
    {{ safe_divide('q.net_interest_income_q * 4', 'q.avg_earning_assets_q') }}         as nim,
    -- efficiency excludes amortisation and impairment of intangibles, as in the FDIC's definition
    {{ safe_divide('q.noninterest_expense_q - coalesce(q.intangible_amortization_q, 0)',
                   'q.net_interest_income_q + q.noninterest_income_q') }}             as efficiency_ratio,
    q.tier1_leverage_pct / 100.0                                                       as tier1_leverage,
    {{ safe_divide('q.net_loans', 'q.total_deposits') }}                               as loan_to_deposit,
    {{ safe_divide('q.construction_loans + q.multifamily_loans + q.other_nonfarm_nonres_loans',
                   'q.tier1_capital + q.allowance') }}                                 as cre_concentration,
    -- 58 filings report uninsured deposits below zero (5) or above total deposits (53, 6 banks);
    -- the share is left null there and the filings are listed in docs/data_quality.md
    case when q.uninsured_deposits between 0 and q.total_deposits
         then {{ safe_divide('q.uninsured_deposits', 'q.total_deposits') }} end      as uninsured_share,
    {{ safe_divide('q.allowance', 'q.noncurrent_loans') }}                             as allowance_coverage,
    {{ safe_divide('q.past_due_30_89', 'q.gross_loans') }}                             as early_delinquency_rate
from q
join {{ ref('dim_bank') }} v
    on v.cert = q.cert and q.quarter_end between v.valid_from and v.valid_to
join {{ ref('dim_peer_group') }} pg
    on q.total_assets >= pg.min_assets and q.total_assets < pg.max_assets
