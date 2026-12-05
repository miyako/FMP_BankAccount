#!/bin/bash
# Launch the desktop UI with the 4D application (not tool4d).
# Creates the data file on first run; On Startup seeds the demo data.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="${FOURD_APP:-/Applications/4D 21.2/4D.app/Contents/MacOS/4D}"
DATA="$ROOT/Data/data.4DD"
mkdir -p "$ROOT/Data"
if [ -f "$DATA" ]; then
  exec "$APP" --project "$ROOT/Project/FMP_BankAccount.4DProject" --data "$DATA"
else
  exec "$APP" --project "$ROOT/Project/FMP_BankAccount.4DProject" --data "$DATA" --create-data
fi
