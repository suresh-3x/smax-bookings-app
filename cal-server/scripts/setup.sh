#!/bin/bash
set -euo pipefail

# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  Cal.com Server Setup for SMax Bookings App                                ║
# ║  Generates secrets, configures .env, and starts the full stack             ║
# ╚══════════════════════════════════════════════════════════════════════════════╝

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CAL_SERVER_DIR="$(dirname "$SCRIPT_DIR")"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  SMax Bookings - Cal.com Server Setup"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Check prerequisites
command -v docker >/dev/null 2>&1 || { echo "Error: docker is required but not installed."; exit 1; }
command -v openssl >/dev/null 2>&1 || { echo "Error: openssl is required but not installed."; exit 1; }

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
if [ -d "$CALCOM_DIR" ]; then
    echo "  Found cal.com at: $CALCOM_DIR"
else
    echo "  Warning: cal.com not found at $CALCOM_DIR"
    echo "  Update CALCOM_SOURCE_DIR in .env to point to your cal.com repo"
    echo "  Or clone it: git clone https://github.com/calcom/cal.com.git ~/cal.com"
fi

# Start infrastructure services first (DB + Redis)
echo ""
echo "[3/4] Starting database and Redis..."
docker compose up -d database redis mailhog
echo "  Waiting for database to be ready..."
sleep 5

# Check database health
until docker compose exec -T database pg_isready -U calcom -d calendso >/dev/null 2>&1; do
    echo "  Still waiting for database..."
    sleep 2
done
echo "  Database is ready!"

# Start application services
echo ""
echo "[4/4] Starting Cal.com services..."
echo "  This may take a while on first run (building images)..."
docker compose up -d

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Setup Complete!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "  Services:"
echo "    Cal.com Web:    http://localhost:3000"
echo "    Cal.com API v2: http://localhost:5555/api/v2"
echo "    MailHog UI:     http://localhost:8025"
echo "    Prisma Studio:  http://localhost:5556"
echo ""
echo "  First Steps:"
echo "    1. Open http://localhost:3000 and create your admin account"
echo "    2. Go to Settings > Organizations to create an org"
echo "    3. Generate an API key at Settings > Developer > API Keys"
echo "    4. Use the API key in the SMax Bookings iOS app"
echo ""
echo "  Useful commands:"
echo "    docker compose logs -f         # Watch all logs"
echo "    docker compose logs -f calcom  # Watch web app logs"
echo "    docker compose ps              # Check service status"
echo "    docker compose down            # Stop all services"
echo "    docker compose down -v         # Stop + delete data"
echo ""
