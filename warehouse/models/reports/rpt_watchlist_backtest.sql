-- How well the rule count separates banks that later failed from those that did not, for thresholds 1 to 6.
--   detection: share of failed banks (with Call Report data) flagged on a filing made 2 to 8 quarters
--              before the failure quarter (early enough to act on, recent enough to be about this failure)
--   precision: of flagged bank-quarters whose next 4 quarters are known, the share that failed within 4 quarters
--   false alarm rate: share of bank-quarters that did not fail within 4 quarters but were flagged
with w as (
    select w.*, q.quarter_index
    from {{ ref('fact_watchlist') }} w
    join {{ ref('dim_quarter') }} q using (quarter_end)
),
fail as (
    select cert, fail_date,
           extract(year from fail_date)::int * 4 + extract(quarter from fail_date)::int as fail_quarter_index
    from {{ ref('fact_failure') }}
    where has_call_report_data
),
latest as (select max(quarter_index) as latest_index from w),
labelled as (
    select w.*,
           f.cert is not null                                                   as bank_failed,
           f.fail_quarter_index - w.quarter_index                               as quarters_to_failure,
           (f.cert is not null and f.fail_quarter_index - w.quarter_index between 1 and 4) as failed_within_4q,
           w.quarter_index <= (select latest_index from latest) - 4             as outcome_known
    from w
    left join fail f on f.cert = w.cert
),
thresholds as (select generate_series(1, 6) as k)

select
    t.k                                                                         as min_rule_hits,
    (select count(*) from fail)                                                 as failed_banks,
    count(distinct l.cert) filter (where l.bank_failed and l.rule_hits >= t.k and l.quarters_to_failure between 2 and 8)
                                                                                as failed_banks_flagged_early,
    round(100.0 * count(distinct l.cert) filter (where l.bank_failed and l.rule_hits >= t.k and l.quarters_to_failure between 2 and 8)
          / (select count(*) from fail), 1)                                     as detection_pct,
    count(*) filter (where l.outcome_known and l.rule_hits >= t.k)              as flagged_bank_quarters,
    count(*) filter (where l.outcome_known and l.rule_hits >= t.k and l.failed_within_4q)
                                                                                as flagged_then_failed,
    round(100.0 * count(*) filter (where l.outcome_known and l.rule_hits >= t.k and l.failed_within_4q)
          / nullif(count(*) filter (where l.outcome_known and l.rule_hits >= t.k), 0), 2) as precision_pct,
    round(100.0 * count(*) filter (where l.outcome_known and not l.failed_within_4q and l.rule_hits >= t.k)
          / nullif(count(*) filter (where l.outcome_known and not l.failed_within_4q), 0), 2) as false_alarm_pct
from thresholds t
cross join labelled l
group by t.k
order by t.k
