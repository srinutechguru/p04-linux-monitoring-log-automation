#!/usr/bin/env bash
set -euo pipefail

echo "[1/3] Setting executable permissions on scripts/*.sh..."
chmod +x scripts/*.sh
echo "  [OK] Permissions updated."

echo "[2/3] Ensuring .env exists from .env.example..."
if [[ ! -f .env && -f .env.example ]]; then
  cp .env.example .env
  echo "  [OK] Created .env from .env.example."
else
  echo "  [OK] .env already present."
fi

echo "[3/3] Checking .gitignore protects .env and runtime logs..."
if grep -q "^\.env$" .gitignore && grep -q "^\*\.log$" .gitignore; then
  echo "  [OK] .gitignore properly configured."
else
  echo "  [WARN] Check .gitignore for .env and *.log entries!"
fi

echo "[DONE] Autofix checks completed."


### Note: Run ./scripts/autofix.sh right after cloning the repo on any new machine to guarantee permissions and .env hygiene.
