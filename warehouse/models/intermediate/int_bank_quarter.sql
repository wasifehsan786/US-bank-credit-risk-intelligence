-- Quarterly flows and average balances for every bank-quarter.
--   * Call Report income is year to date: a quarter = this quarter's YTD minus last quarter's YTD
--     (Q1 is taken as filed). If the previous quarter of the same year is missing, the quarter is left null.
--   * Two average balances are built:
--       avg_*_q    = (this quarter-end + previous quarter-end) / 2, for the quarterly KPIs
--       avg_*_ytd  = (prior December + every quarter-end so far this year) / (n + 1), the FDIC's method,
--                    used to reconcile with the FDIC's published year-to-date ratios.
with base as (
    select
        f.*,
        extract(year from quarter_end)::int                         as year,
        extract(quarter from quarter_end)::int                      as quarter,
        extract(year from quarter_end)::int * 4
            + extract(quarter from quarter_end)::int                as quarter_index
    from {{ ref('stg_fdic__financials') }} f
),

lagged as (
    select
        b.*,
        lag(quarter_index) over w                                   as prev_quarter_index,
        lag(total_assets) over w                                    as prev_total_assets,
        lag(gross_loans) over w                                     as prev_gross_loans,
        lag(earning_assets) over w                                  as prev_earning_assets,
        lag(net_income_ytd) over w                                  as prev_net_income_ytd,
        lag(net_interest_income_ytd) over w                         as prev_net_interest_income_ytd,
        lag(noninterest_income_ytd) over w                          as prev_noninterest_income_ytd,
        lag(noninterest_expense_ytd) over w                         as prev_noninterest_expense_ytd,
        lag(intangible_amortization_ytd) over w                     as prev_intangible_amortization_ytd,
        lag(net_chargeoffs_ytd) over w                              as prev_net_chargeoffs_ytd,
        -- running sums of quarter-end balances within the calendar year
        sum(total_assets) over y                                    as sum_assets_ytd,
        sum(gross_loans) over y                                     as sum_loans_ytd,
        sum(earning_assets) over y                                  as sum_earning_assets_ytd,
        count(*) over y                                             as points_ytd
    from base b
    window w as (partition by cert order by quarter_end),
           y as (partition by cert, year order by quarter_end rows between unbounded preceding and current row)
),

prior_december as (
    select cert, year + 1 as year,
           total_assets as dec_assets, gross_loans as dec_loans, earning_assets as dec_earning_assets
    from base
    where quarter = 4
)

select
    l.cert,
    l.quarter_end,
    l.year,
    l.quarter,
    l.quarter_index,
    (l.prev_quarter_index = l.quarter_index - 1)                    as has_previous_quarter,

    -- quarterly flows
    case when l.quarter = 1 then l.net_income_ytd
         when l.prev_quarter_index = l.quarter_index - 1 then l.net_income_ytd - l.prev_net_income_ytd end
                                                                    as net_income_q,
    case when l.quarter = 1 then l.net_interest_income_ytd
         when l.prev_quarter_index = l.quarter_index - 1 then l.net_interest_income_ytd - l.prev_net_interest_income_ytd end
                                                                    as net_interest_income_q,
    case when l.quarter = 1 then l.noninterest_income_ytd
         when l.prev_quarter_index = l.quarter_index - 1 then l.noninterest_income_ytd - l.prev_noninterest_income_ytd end
                                                                    as noninterest_income_q,
    case when l.quarter = 1 then l.noninterest_expense_ytd
         when l.prev_quarter_index = l.quarter_index - 1 then l.noninterest_expense_ytd - l.prev_noninterest_expense_ytd end
                                                                    as noninterest_expense_q,
    case when l.quarter = 1 then l.intangible_amortization_ytd
         when l.prev_quarter_index = l.quarter_index - 1
         then l.intangible_amortization_ytd - l.prev_intangible_amortization_ytd end
                                                                    as intangible_amortization_q,
    case when l.quarter = 1 then l.net_chargeoffs_ytd
         when l.prev_quarter_index = l.quarter_index - 1 then l.net_chargeoffs_ytd - l.prev_net_chargeoffs_ytd end
                                                                    as net_chargeoffs_q,

    -- two-point quarterly averages
    case when l.prev_quarter_index = l.quarter_index - 1
         then (l.total_assets + l.prev_total_assets) / 2.0 end      as avg_assets_q,
    case when l.prev_quarter_index = l.quarter_index - 1
         then (l.gross_loans + l.prev_gross_loans) / 2.0 end        as avg_loans_q,
    case when l.prev_quarter_index = l.quarter_index - 1
         then (l.earning_assets + l.prev_earning_assets) / 2.0 end  as avg_earning_assets_q,

    -- FDIC-method year-to-date averages (null when the prior December is missing)
    (d.dec_assets + l.sum_assets_ytd) / (l.points_ytd + 1.0)        as avg_assets_ytd,
    (d.dec_loans + l.sum_loans_ytd) / (l.points_ytd + 1.0)          as avg_loans_ytd,
    (d.dec_earning_assets + l.sum_earning_assets_ytd) / (l.points_ytd + 1.0)
                                                                    as avg_earning_assets_ytd
from lagged l
left join prior_december d
    on d.cert = l.cert and d.year = l.year
