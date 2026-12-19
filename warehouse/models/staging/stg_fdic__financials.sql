-- One row per bank (FDIC certificate) and quarter-end, with readable names.
-- Dollar amounts stay in thousands; income-statement fields are year to date, as filed.
select
    cert::int                                   as cert,
    to_date(repdte::text, 'YYYYMMDD')           as quarter_end,
    name                                        as bank_name,
    stalp                                       as state,
    bkclass                                     as charter_class,
    regagnt                                     as regulator,
    specgrp::int                                as specialty_group,
    cb::int                                     as community_bank_flag,

    -- balance sheet
    asset                                       as total_assets,
    lnlsgr                                      as gross_loans,
    lnlsnet                                     as net_loans,
    lnatres                                     as allowance,
    dep                                         as total_deposits,
    depunins                                    as uninsured_deposits,
    eqtot                                       as total_equity,
    intan                                       as intangible_assets,
    rbct1j                                      as tier1_capital,
    rbc1aaj                                     as tier1_leverage_pct,
    ernast                                      as earning_assets,
    ore                                         as other_real_estate_owned,

    -- credit quality (all loans)
    nclnls                                      as noncurrent_loans,
    nalnls                                      as nonaccrual_loans,
    p3lnls                                      as past_due_30_89,
    p9lnls                                      as past_due_90_plus,

    -- income statement, year to date
    netinc                                      as net_income_ytd,
    nim                                         as net_interest_income_ytd,
    nonii                                       as noninterest_income_ytd,
    nonix                                       as noninterest_expense_ytd,
    eamintan                                    as intangible_amortization_ytd,
    intinc                                      as interest_income_ytd,
    eintexp                                     as interest_expense_ytd,
    ntlnls                                      as net_chargeoffs_ytd,
    drlnls                                      as chargeoffs_ytd,
    crlnls                                      as recoveries_ytd,

    -- commercial real estate components
    lnrecons                                    as construction_loans,
    lnremult                                    as multifamily_loans,
    lnrenres                                    as nonfarm_nonres_loans,
    lnrenrow                                    as owner_occupied_cre_loans,
    lnrenrot                                    as other_nonfarm_nonres_loans,

    -- loan categories (kept with FDIC stems for the unpivot in int_loan_quality)
    lnrecons as ln_recons, lnrenres as ln_renres, lnremult as ln_remult, lnreres as ln_reres,
    lnreag as ln_reag, lnci as ln_ci, lncon as ln_con, lnag as ln_ag,
    p3recons as p3_recons, p3renres as p3_renres, p3remult as p3_remult, p3reres as p3_reres,
    p3reag as p3_reag, p3ci as p3_ci, p3con as p3_con, p3ag as p3_ag,
    p9recons as p9_recons, p9renres as p9_renres, p9remult as p9_remult, p9reres as p9_reres,
    p9reag as p9_reag, p9ci as p9_ci, p9con as p9_con, p9ag as p9_ag,
    narecons as na_recons, narenres as na_renres, naremult as na_remult, nareres as na_reres,
    nareag as na_reag, naci as na_ci, nacon as na_con, naag as na_ag,
    ncrecons as nc_recons, ncrenres as nc_renres, ncremult as nc_remult, ncreres as nc_reres,
    ncreag as nc_reag, ncci as nc_ci, nccon as nc_con, ncag as nc_ag,
    ntrecons as nt_recons, ntrenres as nt_renres, ntremult as nt_remult, ntreres as nt_reres,
    ntreag as nt_reag, ntci as nt_ci, ntcon as nt_con, ntag as nt_ag,

    -- the FDIC's own figures, used only for reconciliation
    roa / 100.0                                 as fdic_roa,
    nimy / 100.0                                as fdic_nim,
    eeffr / 100.0                               as fdic_efficiency,
    ntlnlsr / 100.0                             as fdic_nco_rate,
    nclnlsr / 100.0                             as fdic_noncurrent_rate,
    lnlsdepr / 100.0                            as fdic_loan_to_deposit,
    lnresncr / 100.0                            as fdic_allowance_coverage,
    lnatresr / 100.0                            as fdic_allowance_to_loans,
    asset5                                      as fdic_avg_assets_ytd,
    ernast5                                     as fdic_avg_earning_assets_ytd,
    netincq                                     as fdic_net_income_q,
    ntlnlsq                                     as fdic_net_chargeoffs_q,
    nimq                                        as fdic_net_interest_income_q
from {{ source('fdic', 'financials') }}
