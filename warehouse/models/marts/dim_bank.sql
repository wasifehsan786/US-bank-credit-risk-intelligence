-- Type 2 bank dimension: one row per version of a bank's name, state, charter class and regulator.
-- Facts join on cert and a quarter-end inside [valid_from, valid_to].
with life as (
    select cert, min(quarter_end) as first_filing, max(quarter_end) as last_filing
    from {{ ref('stg_fdic__financials') }}
    group by cert
),
latest as (select max(quarter_end) as latest_quarter from {{ ref('stg_fdic__financials') }})

select
    md5(v.cert::text || '|' || v.version_number::text)              as bank_key,
    v.cert,
    v.version_number,
    v.bank_name,
    v.state,
    v.charter_class,
    v.regulator,
    v.valid_from,
    v.valid_to,
    v.valid_to = date '9999-12-31'                                  as is_current_version,
    life.first_filing,
    life.last_filing,
    life.last_filing = latest.latest_quarter                        as is_active,
    f.fail_date is not null                                         as has_failed,
    f.fail_date,
    i.holding_company,
    i.successor_cert
from {{ ref('int_bank_versions') }} v
join life on life.cert = v.cert
cross join latest
left join {{ ref('stg_fdic__failures') }} f on f.cert = v.cert
left join {{ ref('stg_fdic__institutions') }} i on i.cert = v.cert
