#!/usr/bin/env bash
# Vulcan against a local Postgres (127.0.0.1:55433, database retail_dev). Usage: ./run-local.sh plan --auto-apply
set -euo pipefail
cd "$(dirname "$0")/retail-360"
mkdir -p local-secrets
[ -f local-secrets/analyticspg_config.yaml ] || printf 'connection:\n  type: postgres\n  host: 127.0.0.1\n  port: 55433\n  user: postgres\n  password: postgres\n  database: retail_dev\n' > local-secrets/analyticspg_config.yaml
export DATAOS_SECRET_DIR="$PWD/local-secrets" DATAOS_TENANT_ID="${DATAOS_TENANT_ID:-local}"
exec "${VULCAN:-vulcan}" --gateway local "$@"
