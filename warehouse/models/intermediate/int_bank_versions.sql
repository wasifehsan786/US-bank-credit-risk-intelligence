-- Slowly changing (type 2) history of each bank's descriptive attributes, built from the quarterly filings.
-- A new version starts whenever the name, state, charter class or primary regulator changes
-- (renames, charter conversions, relocations after a merger). Gaps-and-islands: a running count of changes
-- numbers the versions; each version is valid until the day before the next one starts.
with attrs as (
    select
        cert, quarter_end, bank_name, state, charter_class, regulator,
        case when lag(concat_ws('|', bank_name, state, charter_class, regulator))
                      over (partition by cert order by quarter_end)
                  is distinct from concat_ws('|', bank_name, state, charter_class, regulator)
             then 1 else 0 end                                      as is_change
    from {{ ref('stg_fdic__financials') }}
),

numbered as (
    select *, sum(is_change) over (partition by cert order by quarter_end) as version_number
    from attrs
),

versions as (
    select
        cert, version_number,
        min(bank_name) as bank_name, min(state) as state,
        min(charter_class) as charter_class, min(regulator) as regulator,
        min(quarter_end) as first_quarter_in_version,
        max(quarter_end) as last_quarter_in_version
    from numbered
    group by cert, version_number
)

select
    v.*,
    -- validity runs from the day after the previous version's last filing, so every date is covered once
    coalesce(lag(last_quarter_in_version) over w + 1, date '1900-01-01')   as valid_from,
    coalesce(lead(first_quarter_in_version) over w - 1, date '9999-12-31') as valid_to
from versions v
window w as (partition by cert order by version_number)
