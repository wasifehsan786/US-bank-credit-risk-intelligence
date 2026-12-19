-- Peer groups by total assets (thousands of dollars), the usual supervisory size bands.
select * from (values
    (1, 'Under $1B',     0::numeric,        1000000::numeric),
    (2, '$1B-$10B',      1000000,           10000000),
    (3, '$10B-$100B',    10000000,          100000000),
    (4, 'Over $100B',    100000000,         1e15)
) as t(peer_group_id, peer_group, min_assets, max_assets)
