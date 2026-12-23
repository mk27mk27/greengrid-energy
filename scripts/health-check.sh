#!/usr/bin/env bash
set -euo pipefail

APP_URL="${APP_URL:-http://127.0.0.1:8000}"
PROM_URL="${PROM_URL:-http://127.0.0.1:9090}"

echo "Checking Flask health endpoint..."
curl --fail --silent --show-error "$APP_URL/health"
echo

echo "Checking Prometheus readiness..."
curl --fail --silent --show-error "$PROM_URL/-/ready"
echo

echo "Health checks passed."
