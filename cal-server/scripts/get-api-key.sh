#!/bin/bash
set -euo pipefail

# Generate a Cal.com API key directly via the database
# Useful for automated setup or when the UI isn't accessible

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CAL_SERVER_DIR="$(dirname "$SCRIPT_DIR")"

cd "$CAL_SERVER_DIR"

# Load .env
if [ -f .env ]; then
    export $(grep -v '^#' .env | grep -v '^$' | xargs)
fi

DB_USER="${POSTGRES_USER:-calcom}"
DB_PASS="${POSTGRES_PASSWORD:-calcom_secret}"
DB_NAME="${POSTGRES_DB:-calendso}"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Cal.com API Key Generator"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Check if the user exists
USER_COUNT=$(docker compose exec -T database psql -U "$DB_USER" -d "$DB_NAME" -t -c "SELECT COUNT(*) FROM users;" 2>/dev/null | tr -d ' ')

if [ "$USER_COUNT" = "0" ] || [ -z "$USER_COUNT" ]; then
    echo "No users found. Please create an account at http://localhost:3000 first."
    exit 1
fi

echo "Available users:"
docker compose exec -T database psql -U "$DB_USER" -d "$DB_NAME" -t -c \
    "SELECT id, email, username FROM users ORDER BY id;" 2>/dev/null

echo ""
read -p "Enter user ID to generate API key for: " USER_ID

# Generate a random API key
# Cal.com API v2 strips the "cal_" prefix before hashing (see lib/api-key/index.ts)
# so we must hash only the part after the prefix.
KEY_SUFFIX="$(openssl rand -hex 16)"
API_KEY="cal_${KEY_SUFFIX}"
HASHED_KEY=$(echo -n "$KEY_SUFFIX" | shasum -a 256 | cut -d' ' -f1)

# Insert the API key
docker compose exec -T database psql -U "$DB_USER" -d "$DB_NAME" -c \
    "INSERT INTO \"ApiKey\" (id, \"userId\", note, \"hashedKey\", \"expiresAt\", \"createdAt\") VALUES ('$(openssl rand -hex 12)', $USER_ID, 'Smax Bookings App', '$HASHED_KEY', NOW() + INTERVAL '1 year', NOW());" 2>/dev/null

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  API Key Generated!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "  Your API Key: $API_KEY"
echo ""
echo "  Use this in the Smax Bookings iOS app:"
echo "    Server URL: http://localhost:5555"
echo "    API Key:    $API_KEY"
echo ""
echo "  This key expires in 1 year."
echo ""
