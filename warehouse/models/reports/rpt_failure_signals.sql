-- One row per failed bank with Call Report data: what the rules showed before the failure.
-- first_flag_lead_quarters = how many quarters before the failure quarter the bank first reached
-- 3 or more rule hits within the 8 filings before failing (null if it never did).
with w as (
    select w.*, q.quarter_index
    from {{ ref('fact_watchlist') }} w
    join {{ ref('dim_quarter') }} q using (quarter_end)
),
f as (
    select ff.*,
           extract(year from ff.fail_date)::int * 4 + extract(quarter from ff.fail_date)::int as fail_quarter_index
    from {{ ref('fact_failure') }} ff
    where ff.has_call_report_data
),
window_8 as (
    select f.cert, w.quarter_end, w.rule_hits, f.fail_quarter_index - w.quarter_index as lead_q,
           w.r_noncurrent, w.r_texas, w.r_losses, w.r_capital, w.r_cre, w.r_uninsured,
           w.r_coverage, w.r_chargeoffs, w.r_margin, w.r_efficiency
    from f join w on w.cert = f.cert
    where f.fail_quarter_index - w.quarter_index between 1 and 8
),
last_filing as (
    select distinct on (cert) *
    from window_8
    order by cert, quarter_end desc
)
select
    f.cert, f.bank_name, f.fail_date, f.state, f.assets_at_failure, f.estimated_loss_to_dif, f.loss_rate,
    lf.quarter_end                                                          as last_filing,
    lf.rule_hits                                                            as rule_hits_at_last_filing,
    concat_ws(', ',
        case when lf.r_noncurrent = 1 then 'noncurrent loans' end,
        case when lf.r_texas = 1 then 'Texas ratio' end,
        case when lf.r_losses = 1 then 'losses' end,
        case when lf.r_capital = 1 then 'capital' end,
        case when lf.r_cre = 1 then 'CRE concentration' end,
        case when lf.r_uninsured = 1 then 'uninsured deposits' end,
        case when lf.r_coverage = 1 then 'allowance coverage' end,
        case when lf.r_chargeoffs = 1 then 'charge-offs' end,
        case when lf.r_margin = 1 then 'margin squeeze' end,
        case when lf.r_efficiency = 1 then 'efficiency' end)                as rules_at_last_filing,
    (select max(lead_q) from window_8 x where x.cert = f.cert and x.rule_hits >= 3) as first_flag_lead_quarters
from f
left join last_filing lf on lf.cert = f.cert
