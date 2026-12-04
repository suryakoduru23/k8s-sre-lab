#!/usr/bin/env bash
# Generates traffic (with ~10% errors) so dashboards, HPA and SLO alerts have data.
# Usage: ./scripts/load-test.sh [requests]
set -euo pipefail
N="${1:-2000}"
URL="http://localhost"

for i in $(seq 1 "$N"); do
  if (( i % 10 == 0 )); then
    curl -s -o /dev/null -H 'Host: sre-lab.localhost' "$URL/fail" &
  else
    curl -s -o /dev/null -H 'Host: sre-lab.localhost' "$URL/" &
  fi
  (( i % 50 == 0 )) && wait
done
wait
echo ">> Sent $N requests"
