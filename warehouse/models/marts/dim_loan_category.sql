-- The eight Call Report loan categories analysed for credit quality.
select * from (values
    ('recons', 'Construction and land development', 'Commercial real estate', 1),
    ('renres', 'Nonfarm nonresidential real estate', 'Commercial real estate', 2),
    ('remult', 'Multifamily real estate',            'Commercial real estate', 3),
    ('reres',  '1-4 family residential',             'Residential',            4),
    ('reag',   'Farmland',                           'Agriculture',            5),
    ('ci',     'Commercial and industrial',          'Commercial',             6),
    ('con',    'Consumer',                           'Consumer',               7),
    ('ag',     'Agricultural production',            'Agriculture',            8)
) as t(category_code, category_name, category_group, sort_order)
