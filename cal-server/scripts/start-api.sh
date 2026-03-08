#!/bin/bash
set -euo pipefail

# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  Start Cal.com API v2 natively (bypasses Docker ARM64 incompatibility)     ║
# ║  Uses pre-built dist at ~/cal.com/apps/api/v2/dist/                        ║
# ╚══════════════════════════════════════════════════════════════════════════════╝

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CAL_SERVER_DIR="$(dirname "$SCRIPT_DIR")"
ENV_FILE="$CAL_SERVER_DIR/.env"

# ── Load .env ─────────────────────────────────────────────────────────────────
if [ ! -f "$ENV_FILE" ]; then
    echo "Error: $ENV_FILE not found. Run ./scripts/setup.sh first."
    exit 1
fi

# Read a specific variable from .env (handles values containing = signs)
get_env() {
    grep "^${1}=" "$ENV_FILE" | head -1 | cut -d= -f2-
}

CALCOM_SOURCE_DIR="$(get_env CALCOM_SOURCE_DIR)"
CALCOM_SOURCE_DIR="${CALCOM_SOURCE_DIR/#\~/$HOME}"

POSTGRES_USER="$(get_env POSTGRES_USER)"
POSTGRES_PASSWORD="$(get_env POSTGRES_PASSWORD)"
POSTGRES_DB="$(get_env POSTGRES_DB)"
DB_PORT="$(get_env DB_PORT)"
REDIS_PORT="$(get_env REDIS_PORT)"
API_PORT="$(get_env API_PORT)"
NEXTAUTH_SECRET="$(get_env NEXTAUTH_SECRET)"
JWT_SECRET="$(get_env JWT_SECRET)"
CALENDSO_ENCRYPTION_KEY="$(get_env CALENDSO_ENCRYPTION_KEY)"
CALCOM_SERVICE_ACCOUNT_ENCRYPTION_KEY="$(get_env CALCOM_SERVICE_ACCOUNT_ENCRYPTION_KEY)"
STRIPE_API_KEY="$(get_env STRIPE_API_KEY)"
STRIPE_WEBHOOK_SECRET="$(get_env STRIPE_WEBHOOK_SECRET)"

# Apply defaults for any missing values
POSTGRES_USER="${POSTGRES_USER:-calcom}"
POSTGRES_PASSWORD="${POSTGRES_PASSWORD:-calcom_secret}"
POSTGRES_DB="${POSTGRES_DB:-calendso}"
DB_PORT="${DB_PORT:-5432}"
REDIS_PORT="${REDIS_PORT:-6379}"
API_PORT="${API_PORT:-5555}"

# ── Validate required secrets ─────────────────────────────────────────────────
for var in NEXTAUTH_SECRET JWT_SECRET CALENDSO_ENCRYPTION_KEY CALCOM_SERVICE_ACCOUNT_ENCRYPTION_KEY STRIPE_API_KEY; do
    [[ -z "${!var}" ]] && { echo "Error: $var is not set in $ENV_FILE. Run ./scripts/setup.sh first."; exit 1; }
done

# ── Locate pre-built dist ─────────────────────────────────────────────────────
MAIN_JS="$CALCOM_SOURCE_DIR/apps/api/v2/dist/apps/api/v2/src/main.js"
if [ ! -f "$MAIN_JS" ]; then
    echo "Error: Pre-built dist not found at $MAIN_JS"
    echo "Expected: $CALCOM_SOURCE_DIR/apps/api/v2/dist/"
    exit 1
fi

# ── Check if already running ───────────────────────────────────────────────────
if lsof -i :"$API_PORT" -sTCP:LISTEN -t >/dev/null 2>&1; then
    EXISTING_PID=$(lsof -i :"$API_PORT" -sTCP:LISTEN -t)
    echo "Cal.com API is already running on port $API_PORT (PID: $EXISTING_PID)"
    echo "API available at http://localhost:$API_PORT"
    exit 0
fi

# ── Build DB URL ──────────────────────────────────────────────────────────────
DB_URL="postgresql://${POSTGRES_USER}:${POSTGRES_PASSWORD}@localhost:${DB_PORT}/${POSTGRES_DB}"

# ── Start API ─────────────────────────────────────────────────────────────────
echo "Starting Cal.com API v2 on port $API_PORT..."
echo "  Source: $CALCOM_SOURCE_DIR"
echo "  Dev bypass: IS_E2E=true, IS_TEAM_BILLING_ENABLED=false"

cd "$CALCOM_SOURCE_DIR"
DATABASE_URL="$DB_URL" \
DATABASE_READ_URL="$DB_URL" \
DATABASE_WRITE_URL="$DB_URL" \
DATABASE_DIRECT_URL="$DB_URL" \
REDIS_URL="redis://localhost:${REDIS_PORT}" \
NEXTAUTH_SECRET="$NEXTAUTH_SECRET" \
JWT_SECRET="$JWT_SECRET" \
CALENDSO_ENCRYPTION_KEY="$CALENDSO_ENCRYPTION_KEY" \
CALCOM_SERVICE_ACCOUNT_ENCRYPTION_KEY="$CALCOM_SERVICE_ACCOUNT_ENCRYPTION_KEY" \
STRIPE_API_KEY="${STRIPE_API_KEY:-sk_test_dummy}" \
STRIPE_WEBHOOK_SECRET="${STRIPE_WEBHOOK_SECRET:-whsec_dummy}" \
API_PORT="$API_PORT" \
NODE_ENV=production \
IS_E2E=true \
IS_TEAM_BILLING_ENABLED=false \
CALCOM_LICENSE_KEY="c4234812-12ab-42s6-a1e3-55bedd4a5bb7" \
node "$MAIN_JS" &

API_PID=$!
echo "  PID: $API_PID"

# Wait briefly for startup
sleep 3

if kill -0 "$API_PID" 2>/dev/null; then
    echo ""
    echo "Cal.com API v2 is running!"
    echo "  API:     http://localhost:$API_PORT/api/v2"
    echo "  Swagger: http://localhost:$API_PORT/docs"
    echo ""
    echo "To stop: kill $API_PID"
else
    echo "Error: API process exited unexpectedly. Check logs above."
    exit 1
fi
