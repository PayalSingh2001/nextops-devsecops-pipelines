#!/usr/bin/env bash
set -euo pipefail

# Enforces the NextOps HLD deployment order:
# 1. Database Deployment (nextops-database -> postgresql-vm)
# 2. Backend Deployment (nextops-ingestion-service + nextops-query-service -> backend-vm1..4)
# 3. Frontend Deployment (nextops-dashboard -> frontend-vm1..4)

EXPECTED_ORDER=(
  "nextops-database"
  "nextops-ingestion-service"
  "nextops-query-service"
  "nextops-dashboard"
)

ORCHESTRATOR="azure-pipelines/nextops-master-orchestrator.yml"

if [[ ! -f "$ORCHESTRATOR" ]]; then
  echo "ERROR: Missing $ORCHESTRATOR"
  exit 1
fi

last_line=0
for repo in "${EXPECTED_ORDER[@]}"; do
  line=$(grep -n "$repo" "$ORCHESTRATOR" | head -n1 | cut -d: -f1 || true)
  if [[ -z "$line" ]]; then
    echo "ERROR: $repo missing from $ORCHESTRATOR"
    exit 1
  fi
  if (( line <= last_line )); then
    echo "ERROR: Deployment order violation at $repo (line $line <= $last_line)"
    exit 1
  fi
  last_line=$line
  echo "[OK] $repo scheduled at line $line"
done

echo "All 4 NextOps repositories follow the HLD deployment order (Database -> Backend -> Frontend)."
