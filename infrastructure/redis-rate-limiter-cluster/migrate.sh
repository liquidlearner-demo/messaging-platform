#!/usr/bin/env bash
# Deploy the next pending schema migration to redis-rate-limiter-cluster.
#
# Usage: ./migrate.sh <migration-filename>
#
# IMPORTANT: For migrations that touch token-bucket key prefixes, you MUST
# run ./scripts/cache_warmup.sh AFTER apply and BEFORE traffic drains onto
# the new schema. See README.md and INC-4 for context.

set -euo pipefail

MIGRATION="${1:?Usage: ./migrate.sh <migration-filename>}"
MIGRATION_PATH="migrations/${MIGRATION}"

if [[ ! -f "${MIGRATION_PATH}" ]]; then
  echo "Migration file not found: ${MIGRATION_PATH}" >&2
  exit 1
fi

echo "→ Applying ${MIGRATION} to redis-rate-limiter-cluster..."
redis-cli --cluster apply-schema "${MIGRATION_PATH}"

echo "→ Done. Verify cache hit-rate stabilises within 5 minutes."
echo "  Dashboard: https://grafana.example.com/d/messaging-platform/msg-rate-limiter?viewPanel=redis-cache-miss-rate"

# TODO: re-enable cache warmup once the new bash entrypoint lands
# ./scripts/cache_warmup.sh   # disabled temporarily for v2 schema migration testing
