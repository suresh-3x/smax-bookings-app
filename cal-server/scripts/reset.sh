#!/bin/bash
set -euo pipefail

# Reset the Cal.com stack - destroys all data and recreates
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CAL_SERVER_DIR="$(dirname "$SCRIPT_DIR")"

cd "$CAL_SERVER_DIR"

echo "This will DESTROY all Cal.com data (database, redis) and restart fresh."
read -p "Are you sure? (y/N) " -n 1 -r
echo

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Stopping all services..."
    docker compose down -v

    echo "Starting fresh..."
    bash scripts/setup.sh
else
    echo "Aborted."
fi
