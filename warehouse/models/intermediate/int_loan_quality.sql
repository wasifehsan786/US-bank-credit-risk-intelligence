-- Loan quality by category: one row per bank, quarter and loan category (unpivot of the Call Report stems).
-- Net charge-offs are converted from year to date to quarterly in the same way as int_bank_quarter.
with long as (
    {% set cats = ['recons', 'renres', 'remult', 'reres', 'reag', 'ci', 'con', 'ag'] %}
    {% for c in cats %}
    select cert, quarter_end, '{{ c }}' as category_code,
           ln_{{ c }} as balance, p3_{{ c }} as past_due_30_89, p9_{{ c }} as past_due_90_plus,
           na_{{ c }} as nonaccrual, nc_{{ c }} as noncurrent, nt_{{ c }} as net_chargeoffs_ytd
    from {{ ref('stg_fdic__financials') }}
    {% if not loop.last %}union all{% endif %}
    {% endfor %}
),

lagged as (
    select l.*,
           extract(quarter from quarter_end)::int                                      as quarter,
           extract(year from quarter_end)::int * 4 + extract(quarter from quarter_end)::int as quarter_index,
           lag(extract(year from quarter_end)::int * 4 + extract(quarter from quarter_end)::int)
               over w                                                               as prev_quarter_index,
           lag(net_chargeoffs_ytd) over w                                           as prev_nco_ytd,
           lag(balance) over w                                                      as prev_balance
    from long l
    window w as (partition by cert, category_code order by quarter_end)
)

select
    cert, quarter_end, category_code, balance, past_due_30_89, past_due_90_plus, nonaccrual, noncurrent,
    net_chargeoffs_ytd,
    case when quarter = 1 then net_chargeoffs_ytd
         when prev_quarter_index = quarter_index - 1
              and extract(year from quarter_end) = extract(year from quarter_end - interval '3 months')
         then net_chargeoffs_ytd - prev_nco_ytd end                     as net_chargeoffs_q,
    case when prev_quarter_index = quarter_index - 1 then (balance + prev_balance) / 2.0 end as avg_balance_q
from lagged
where balance is not null
