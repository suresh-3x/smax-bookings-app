# Cal.com Server for Smax Bookings

Self-hosted Cal.com backend for the Smax Bookings iOS app. Runs PostgreSQL and Redis in Docker; Cal.com API v2 runs natively via Node.js.

## Prerequisites

- Docker & Docker Compose
- Node.js (v18+)
- [cal.com source](https://github.com/calcom/cal.com) cloned at `~/cal.com` with pre-built dist

## Quick Start

```bash
# One-command setup (generates secrets, starts everything)
./scripts/setup.sh

# Or manually:
docker compose up -d          # Start DB, Redis, Redis UI
./scripts/start-api.sh        # Start Cal.com API v2 natively
```

## M4 Mac Note (Apple Silicon ARM64)

The Cal.com API v2 runs **natively via Node.js** — not in Docker.

**Why:** `~/cal.com/node_modules` contains macOS Darwin ARM64 native binaries (`.node` files — Prisma, etc.) that are incompatible with Linux containers. Mounting them into a Docker container breaks native modules.

**Solution:** Use the pre-built dist at `~/cal.com/apps/api/v2/dist/` and run directly with `node`. The `./scripts/start-api.sh` script handles this automatically.

## Services

| Service        | URL                          | How it runs              |
|----------------|------------------------------|--------------------------|
| Cal.com Web    | http://localhost:3000        | Docker (pre-built image) |
| Cal.com API v2 | http://localhost:5555/api/v2 | Native Node.js (ARM64)   |
| Swagger UI     | http://localhost:5555/docs   | Native Node.js (ARM64)   |
| Redis UI       | http://localhost:5540        | Docker                   |
| PostgreSQL     | localhost:5432               | Docker                   |
| Redis          | localhost:6379               | Docker                   |

## Connecting the iOS App

1. Run `./scripts/get-api-key.sh` to generate an API key
2. In the Smax Bookings app:
   - Server URL: `http://<your-mac-ip>:5555`
   - API Key: paste your key

## Commands

```bash
docker compose up -d          # Start DB + Redis + Redis UI
docker compose down           # Stop containers
docker compose logs -f        # Watch container logs
docker compose ps             # Check container status
docker compose down -v        # Stop + delete all data
./scripts/start-api.sh        # Start Cal.com API v2 natively
./scripts/get-api-key.sh      # Generate API key via DB
lsof -i :5555                 # Check if API is already running
```

## Configuration

Copy `.env.example` to `.env` and edit as needed. The setup script handles this automatically with generated secrets.

Key settings:
- `CALCOM_SOURCE_DIR` — Absolute path to cal.com repo (no tilde, e.g. `/Users/you/cal.com`)
- `ORGANIZATIONS_ENABLED` — Enable org features (default: `1`)
- `REDIS_UI_PORT` — Redis Insight UI port (default: `5540`)
