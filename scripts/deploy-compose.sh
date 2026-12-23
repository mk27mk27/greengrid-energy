#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if [[ ! -f .env ]]; then
  echo "Missing .env. Copy .env.example and set a unique Grafana password." >&2
  exit 1
fi

docker compose config --quiet
docker compose build app
docker compose up -d
./scripts/health-check.sh

echo "Deployment completed. Verify Grafana dashboards and Prometheus targets before closing the change."
