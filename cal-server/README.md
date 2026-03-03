# Cal.com Server for SMax Bookings

Self-hosted Cal.com backend with Docker Compose. Organizations and team features are enabled by default.

## Prerequisites

- Docker & Docker Compose
- [cal.com source](https://github.com/calcom/cal.com) cloned at `~/cal.com`

## Quick Start

```bash
# One-command setup (generates secrets, starts everything)
./scripts/setup.sh
```

## Services

| Service        | URL                          | Description              |
|----------------|------------------------------|--------------------------|
| Cal.com Web    | http://localhost:3000        | Main web application     |
| Cal.com API v2 | http://localhost:5555/api/v2 | REST API for iOS app     |
| MailHog        | http://localhost:8025        | Email testing UI         |
| Prisma Studio  | http://localhost:5556        | Database admin           |
| PostgreSQL     | localhost:5432               | Database                 |
| Redis          | localhost:6379               | Cache                    |

## Connecting the iOS App

1. Create an account at http://localhost:3000
2. Generate an API key: Settings > Developer > API Keys
3. In the SMax Bookings app:
   - Server URL: `http://<your-mac-ip>:5555`
   - API Key: paste your key

Or use the helper script:
```bash
./scripts/get-api-key.sh
```

## Organization Features

Organizations are enabled by default (`ORGANIZATIONS_ENABLED=1`). After setup:

1. Create an admin account at http://localhost:3000
2. Go to Settings > Organizations
3. Create your organization
4. Invite team members
5. Create team event types (round-robin, collective)

## Commands

```bash
docker compose up -d          # Start all services
docker compose down           # Stop all services
docker compose logs -f        # Watch logs
docker compose ps             # Check status
./scripts/reset.sh            # Full reset (destroys data)
./scripts/get-api-key.sh      # Generate API key via DB
```

## Configuration

Copy `.env.example` to `.env` and edit as needed. The setup script handles this automatically with generated secrets.

Key settings:
- `CALCOM_SOURCE_DIR` - Path to cal.com repo (default: `~/cal.com`)
- `ORGANIZATIONS_ENABLED` - Enable org features (default: `1`)
- `CALCOM_LICENSE_KEY` - Enterprise license (optional)
