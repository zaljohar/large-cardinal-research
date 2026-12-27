#!/usr/bin/env bash
set -euo pipefail
mkdir -p evidence
unset LEAN_PATH
lean --version | tee evidence/version.txt
lake build Verify Solution 2>&1 | tee evidence/build.log
python3 audit.py
lake comparator --paranoid 2>&1 | tee evidence/comparator.log
bash negative.sh
rc=0
lake comparator --paranoid --solution-from-export=.lake/negative/Negative.ndjson >evidence/negative.log 2>&1 || rc=$?
tail -20 evidence/negative.log
test "$rc" = 1
grep -Fq "theorem statement do not match: 'frozenProof'" evidence/negative.log
lake env lean --run Roots.lean > .lake/AllBerkeley.ndjson
python3 coverage.py
lake check --from-export=.lake/AllBerkeley.ndjson --paranoid 2>&1 | tee evidence/all.log
python3 receipts.py
