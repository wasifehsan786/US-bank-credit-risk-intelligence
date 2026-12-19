-- Early-warning rules, evaluated on every bank-quarter. Each rule is 1 when breached.
-- Thresholds and sources are documented in docs/watchlist_rules.md; rule_hits counts the breaches.
with f as (
    select
        f.*,
        lag(f.roa) over w                                          as prev_roa,
        lag(f.quarter_end) over w                                  as prev_quarter_end,
        lag(f.nim, 4) over w                                       as nim_year_ago,
        lag(f.quarter_end, 4) over w                               as quarter_end_year_ago
    from {{ ref('fact_bank_quarter') }} f
    window w as (partition by f.cert order by f.quarter_end)
),
peer as (
    select quarter_end, peer_group_id, p90 as nco_p90
    from {{ ref('rpt_peer_percentiles') }}
    where kpi = 'nco_rate' and peer_group_id > 0
),
rules as (
    select
        f.bank_key, f.cert, f.quarter_end, f.peer_group_id,
        (f.noncurrent_rate > 0.03)::int                                             as r_noncurrent,
        (f.texas_ratio > 0.50)::int                                                 as r_texas,
        -- two consecutive loss-making quarters (the previous filing is at most 100 days earlier)
        (f.roa < 0 and f.prev_roa < 0 and f.prev_quarter_end > f.quarter_end - 100)::int as r_losses,
        (f.tier1_leverage < 0.08)::int                                              as r_capital,
        (f.cre_concentration > 3.00)::int                                           as r_cre,
        (f.uninsured_share > 0.50)::int                                             as r_uninsured,
        (f.allowance_coverage < 1.00 and f.noncurrent_rate > 0.01)::int             as r_coverage,
        (f.nco_rate > p.nco_p90 and f.nco_rate > 0.005)::int                        as r_chargeoffs,
        (f.nim - f.nim_year_ago < -0.005
             and f.quarter_end_year_ago > f.quarter_end - 370)::int                 as r_margin,
        (f.efficiency_ratio > 0.80)::int                                            as r_efficiency
    from f
    left join peer p on p.quarter_end = f.quarter_end and p.peer_group_id = f.peer_group_id
)
select
    r.*,
    coalesce(r_noncurrent, 0) + coalesce(r_texas, 0) + coalesce(r_losses, 0) + coalesce(r_capital, 0)
        + coalesce(r_cre, 0) + coalesce(r_uninsured, 0) + coalesce(r_coverage, 0) + coalesce(r_chargeoffs, 0)
        + coalesce(r_margin, 0) + coalesce(r_efficiency, 0)                         as rule_hits
from rules r
