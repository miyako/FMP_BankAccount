#!/bin/bash
# Destructive acceptance run: recreates Data/ and executes Test_Acceptance headless.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TOOL4D="${TOOL4D:-/Applications/4D 21.2 LTS (100695)/tool4d.app/Contents/MacOS/tool4d}"
DATA="$ROOT/Data"
rm -rf "$DATA"
mkdir -p "$DATA"
rm -f /tmp/fmp_ba_acceptance.json /tmp/fmp_ba_error.json
"$TOOL4D" --project "$ROOT/Project/FMP_BankAccount.4DProject" \
  --data "$DATA/data.4DD" --create-data --startup-method Test_Acceptance \
  > /tmp/fmp_ba_accept.log 2>&1 || true
cat /tmp/fmp_ba_acceptance.json
python3 - "$ROOT" <<'PY'
import json, sys
p='/tmp/fmp_ba_acceptance.json'
try:
    d=json.load(open(p))
except Exception as e:
    print('no report:', e); sys.exit(1)
print(f"\n{d['passed']} passed, {d['failed']} failed")
sys.exit(0 if d['ok'] else 1)
PY
