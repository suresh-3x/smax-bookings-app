#!/bin/bash
set -euo pipefail

# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  Cal.com Server Setup for Smax Bookings App                                ║
# ║  Generates secrets, configures .env, and starts infrastructure             ║
# ╚══════════════════════════════════════════════════════════════════════════════╝

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CAL_SERVER_DIR="$(dirname "$SCRIPT_DIR")"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Smax Bookings - Cal.com Server Setup"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Check prerequisites
command -v docker >/dev/null 2>&1 || { echo "Error: docker is required but not installed."; exit 1; }
command -v openssl >/dev/null 2>&1 || { echo "Error: openssl is required but not installed."; exit 1; }
command -v node >/dev/null 2>&1 || { echo "Error: node is required but not installed."; exit 1; }

cd "$CAL_SERVER_DIR"

# Create .env from example if it doesn't exist
if [ ! -f .env ]; then
    echo ""
    echo "[1/4] Creating .env from .env.example..."
    cp .env.example .env

    # Generate secrets
    NEXTAUTH_SECRET=$(openssl rand -base64 32)
    CALENDSO_ENCRYPTION_KEY=$(openssl rand -base64 24)
    JWT_SECRET=$(openssl rand -base64 32)
    SERVICE_ACCOUNT_KEY=$(openssl rand -base64 24)

    # Replace empty secrets in .env
    if [[ "$OSTYPE" == "darwin"* ]]; then
        sed -i '' "s|^NEXTAUTH_SECRET=$|NEXTAUTH_SECRET=${NEXTAUTH_SECRET}|" .env
        sed -i '' "s|^CALENDSO_ENCRYPTION_KEY=$|CALENDSO_ENCRYPTION_KEY=${CALENDSO_ENCRYPTION_KEY}|" .env
        sed -i '' "s|^JWT_SECRET=$|JWT_SECRET=${JWT_SECRET}|" .env
        sed -i '' "s|^CALCOM_SERVICE_ACCOUNT_ENCRYPTION_KEY=$|CALCOM_SERVICE_ACCOUNT_ENCRYPTION_KEY=${SERVICE_ACCOUNT_KEY}|" .env
    else
        sed -i "s|^NEXTAUTH_SECRET=$|NEXTAUTH_SECRET=${NEXTAUTH_SECRET}|" .env
        sed -i "s|^CALENDSO_ENCRYPTION_KEY=$|CALENDSO_ENCRYPTION_KEY=${CALENDSO_ENCRYPTION_KEY}|" .env
        sed -i "s|^JWT_SECRET=$|JWT_SECRET=${JWT_SECRET}|" .env
        sed -i "s|^CALCOM_SERVICE_ACCOUNT_ENCRYPTION_KEY=$|CALCOM_SERVICE_ACCOUNT_ENCRYPTION_KEY=${SERVICE_ACCOUNT_KEY}|" .env
    fi

    echo "  Secrets generated and written to .env"
else
    echo ""
    echo "[1/4] .env already exists, skipping..."
fi

# Verify cal.com source directory
echo ""
echo "[2/4] Checking cal.com source..."
CALCOM_DIR=$(grep "^CALCOM_SOURCE_DIR=" .env | cut -d= -f2 || echo "~/cal.com")
CALCOM_DIR="${CALCOM_DIR/#\~/$HOME}"
MAIN_JS="$CALCOM_DIR/apps/api/v2/dist/apps/api/v2/src/main.js"
if [ -d "$CALCOM_DIR" ]; then
    echo "  Found cal.com at: $CALCOM_DIR"
    if [ -f "$MAIN_JS" ]; then
        echo "  Pre-built dist found — API can start natively"
    else
        echo "  Warning: Pre-built dist not found at $MAIN_JS"
        echo "  Build it with: cd $CALCOM_DIR && yarn turbo run build --filter=@calcom/api-v2"
    fi
else
    echo "  Warning: cal.com not found at $CALCOM_DIR"
    echo "  Update CALCOM_SOURCE_DIR in .env (use absolute path, no tilde)"
    echo "  Or clone it: git clone https://github.com/calcom/cal.com.git ~/cal.com"
fi

# Start infrastructure + web services
echo ""
echo "[3/4] Starting database, Redis, Redis UI, and Cal.com Web..."
docker compose up -d database redis redis-ui calcom
echo "  Waiting for database to be ready..."
sleep 5

# Check database health
until docker compose exec -T database pg_isready -U calcom -d calendso >/dev/null 2>&1; do
    echo "  Still waiting for database..."
    sleep 2
done
echo "  Database is ready!"

# Start the Cal.com API natively
echo ""
echo "[4/4] Starting Cal.com API v2 natively..."
"$SCRIPT_DIR/start-api.sh"

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Setup Complete!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "  Services:"
echo "    Cal.com Web:    http://localhost:3000"
echo "    Cal.com API v2: http://localhost:5555/api/v2"
echo "    Swagger UI:     http://localhost:5555/docs"
echo "    Redis UI:       http://localhost:5540"
echo "    PostgreSQL:     localhost:5432"
echo "    Redis:          localhost:6379"
echo ""
echo "  First Steps:"
echo "    1. Generate an API key: ./scripts/get-api-key.sh"
echo "    2. In the Smax Bookings iOS app:"
echo "       Server URL: http://<your-mac-ip>:5555"
echo "       API Key: (from step 1)"
echo ""
echo "  Useful commands:"
echo "    docker compose logs -f        # Watch container logs"
echo "    docker compose ps             # Check container status"
echo "    docker compose down           # Stop containers"
echo "    docker compose down -v        # Stop containers + delete data"
echo "    lsof -i :5555                 # Check if API is running"
echo ""
