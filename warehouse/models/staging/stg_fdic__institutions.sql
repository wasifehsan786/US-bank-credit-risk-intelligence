-- One row per institution certificate: the FDIC's current master record.
select
    cert::int                                       as cert,
    name                                            as bank_name,
    stalp                                           as state,
    bkclass                                         as charter_class,
    regagnt                                         as regulator,
    namehcr                                         as holding_company,
    to_date(nullif(estymd, ''), 'MM/DD/YYYY')       as established_date,
    to_date(nullif(nullif(endefymd, ''), '12/31/9999'), 'MM/DD/YYYY') as inactive_date,
    active::int = 1                                 as is_active,
    nullif(newcert, 0)::int                         as successor_cert
from {{ source('fdic', 'institutions') }}
