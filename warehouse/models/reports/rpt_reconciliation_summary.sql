-- One row per measure: how often my figure agrees with the FDIC's, and by how much it differs when not.
select
    metric,
    kind,
    count(*) filter (where agrees is not null)                              as compared,
    count(*) filter (where agrees)                                          as agree,
    round(100.0 * count(*) filter (where agrees) / nullif(count(*) filter (where agrees is not null), 0), 2)
                                                                            as agree_pct,
    count(*) filter (where mine is null and fdic is not null)               as mine_missing,
    percentile_cont(0.5) within group (order by abs_diff) filter (where agrees = false) as median_diff_when_different
from {{ ref('rpt_reconciliation') }}
group by metric, kind
