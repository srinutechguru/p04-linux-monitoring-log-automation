#!/usr/bin/env bash
set -euo pipefail

echo "[1/4] Checking Bash syntax on all scripts..."
bash -n scripts/system_health.sh
bash -n scripts/log_cleanup.sh
echo "  [OK] Shell syntax valid."

echo "[2/4] Running local health check dry-run..."
LOG_DIR=./logs TEXTFILE_DIR=./metrics ./scripts/system_health.sh

echo "[3/4] Verifying Prometheus .prom output..."
if [[ -f ./metrics/srinutechguru_health.prom ]]; then
  grep "srinutechguru_" ./metrics/srinutechguru_health.prom
  echo "  [OK] Prometheus metrics file generated."
else
  echo "  [ERROR] srinutechguru_health.prom not found!"
  exit 1
fi

echo "[4/4] Checking Docker Compose node-exporter endpoint (if running)..."
if curl -sf --max-time 3 http://localhost:9100/metrics | grep -q "srinutechguru_"; then
  echo "  [OK] http://localhost:9100/metrics serving custom metrics."
else
  echo "  [INFO] node-exporter not running on :9100 (run 'docker compose up -d --build' to test)."
fi



###  Note: Runs safely on both macOS and Linux using temporary ./logs and ./metrics folders (which are already in .gitignore).
