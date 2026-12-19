-- One row per bank failure since 2015, with the last quarter the bank filed before failing.
with last_filing as (
    select cert, max(quarter_end) as last_filed_quarter
    from {{ ref('stg_fdic__financials') }}
    group by cert
)
select
    f.cert,
    f.bank_name,
    f.fail_date,
    f.fail_year,
    f.state,
    f.assets_at_failure,
    f.deposits_at_failure,
    f.estimated_loss_to_dif,
    {{ safe_divide('f.estimated_loss_to_dif', 'f.assets_at_failure') }} as loss_rate,
    f.transaction_type,
    f.acquirer,
    l.last_filed_quarter,
    -- banks that failed in early 2015 last filed in 2014, before the analysis window
    coalesce(l.last_filed_quarter >= date '2015-03-31', false)          as has_call_report_data
from {{ ref('stg_fdic__failures') }} f
left join last_filing l on l.cert = f.cert
where f.fail_date >= date '2015-01-01'
