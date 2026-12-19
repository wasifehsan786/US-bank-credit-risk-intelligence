"""Fail if a fresh export differs from the committed marts: python -m tests.compare_marts NEW_DIR COMMITTED_DIR"""
import os
import sys
from pathlib import Path

import pandas as pd

new, old = map(Path, sys.argv[1:3])
bad = []
for f in sorted(old.glob("*.parquet")):
    a, b = pd.read_parquet(new / f.name), pd.read_parquet(f)
    try:
        pd.testing.assert_frame_equal(a, b, check_dtype=False, rtol=1e-6)
    except AssertionError as e:
        bad.append(f"{f.name}: {str(e).splitlines()[0]}")
print("\n".join(bad) or "marts match the warehouse", flush=True)
# exit without interpreter teardown: pyarrow's thread pool can abort during shutdown on CI runners
os._exit(1 if bad else 0)
