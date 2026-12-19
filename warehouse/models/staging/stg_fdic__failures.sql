-- One row per failed bank. Amounts in thousands of dollars.
select
    cert::int                               as cert,
    name                                    as bank_name,
    to_date(faildate, 'MM/DD/YYYY')         as fail_date,
    failyr::int                             as fail_year,
    qbfasset                                as assets_at_failure,
    qbfdep                                  as deposits_at_failure,
    cost                                    as estimated_loss_to_dif,
    pstalp                                  as state,
    restype                                 as resolution_type,
    restype1                                as transaction_type,
    bidname                                 as acquirer
from {{ source('fdic', 'failures') }}
