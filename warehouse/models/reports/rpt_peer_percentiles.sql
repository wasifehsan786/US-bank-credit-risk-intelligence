-- Peer distribution of each KPI per quarter: 10th, 25th, 50th, 75th and 90th percentiles,
-- for each asset-size peer group and for all banks (peer_group_id 0). Feeds the fan chart.
with long as (
    {% set kpis = ['nco_rate', 'noncurrent_rate', 'texas_ratio', 'roa', 'nim', 'efficiency_ratio', 'tier1_leverage',
                   'loan_to_deposit', 'cre_concentration', 'uninsured_share', 'allowance_coverage'] %}
    {% for k in kpis %}
    select quarter_end, peer_group_id, '{{ k }}' as kpi, {{ k }}::double precision as value
    from {{ ref('fact_bank_quarter') }} where {{ k }} is not null
    {% if not loop.last %}union all{% endif %}
    {% endfor %}
),
both_levels as (
    select quarter_end, peer_group_id, kpi, value from long
    union all
    select quarter_end, 0, kpi, value from long
)
select
    quarter_end, peer_group_id, kpi,
    count(*)                                                    as banks,
    percentile_cont(0.10) within group (order by value)         as p10,
    percentile_cont(0.25) within group (order by value)         as p25,
    percentile_cont(0.50) within group (order by value)         as p50,
    percentile_cont(0.75) within group (order by value)         as p75,
    percentile_cont(0.90) within group (order by value)         as p90
from both_levels
group by quarter_end, peer_group_id, kpi
