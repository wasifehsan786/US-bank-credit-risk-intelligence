-- One row per quarter-end in the analysis window (2015 Q1 onwards).
select distinct
    quarter_end,
    extract(year from quarter_end)::int                             as year,
    extract(quarter from quarter_end)::int                          as quarter,
    extract(year from quarter_end)::int || ' Q' || extract(quarter from quarter_end)::int as quarter_label,
    extract(year from quarter_end)::int * 4 + extract(quarter from quarter_end)::int      as quarter_index
from {{ ref('stg_fdic__financials') }}
where quarter_end >= date '2015-03-31'
