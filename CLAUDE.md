# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

---

## Slack Notifications

**Channel:** `#smax-bookings-dev` — ID `C0AKM4WNQTB` on `smaxcorp.slack.com`

- Use `/slack <message>` to post any message to this channel
- **Always post to Slack when asking for permission** (destructive actions, force push, deleting files, etc.) — post there first, then ask in the terminal too
- Post session summaries, blockers, and major decisions to Slack proactively

---

## FIRST: Read Active Tasks

Before starting any work, check `.tasks/` for active tasks:
```
.tasks/
├── README.md               ← How the task system works
├── feature-parity/         ← [IN_PROGRESS] Cal.com web → iOS parity
│   ├── TASK.md             ← Status, sub-tasks, progress log
│   ├── DECISIONS.md        ← Architectural decisions already made
│   └── LESSONS.md          ← Mistakes made — READ BEFORE STARTING
└── _templates/TASK_TEMPLATE.md
```

**Rule:** Read `TASK.md` + `LESSONS.md` for the relevant task before writing any code. Log your progress and any new lessons at the end of each session.

---

## Project Structure

Two components in this monorepo:
- **`SmaxBookings/`** — iOS app (SwiftUI, iOS 17+, XcodeGen)
- **`cal-server/`** — Self-hosted Cal.com via Docker Compose

## Build & Run

**Prerequisites:** XcodeGen installed (`brew install xcodegen`)

```bash
# Regenerate Xcode project after editing project.yml
xcodegen

# Build via xcodebuild (or open SmaxBookings.xcodeproj in Xcode)
xcodebuild -scheme SmaxBookings -configuration Debug build
```

**Cal-server (Docker + local API):**
```bash
# Start DB + Redis (these work fine via Docker)
cd cal-server && docker compose up -d database redis

# Start Cal.com API v2 directly (Docker build fails on Apple Silicon ARM64)
# The pre-built dist exists at ~/cal.com/apps/api/v2/dist/
source cal-server/.env  # or export vars manually
cd ~/cal.com && DATABASE_URL="postgresql://calcom:$POSTGRES_PASSWORD@localhost:5432/calendso" \
  DATABASE_READ_URL="$DATABASE_URL" DATABASE_WRITE_URL="$DATABASE_URL" \
  DATABASE_DIRECT_URL="$DATABASE_URL" REDIS_URL="redis://localhost:6379" \
  NEXTAUTH_SECRET="$NEXTAUTH_SECRET" JWT_SECRET="$JWT_SECRET" \
  CALENDSO_ENCRYPTION_KEY="$CALENDSO_ENCRYPTION_KEY" \
  CALCOM_SERVICE_ACCOUNT_ENCRYPTION_KEY="$CALCOM_SERVICE_ACCOUNT_ENCRYPTION_KEY" \
  API_PORT=5555 NODE_ENV=production \
  node apps/api/v2/dist/apps/api/v2/src/main.js

# Check if already running
lsof -i :5555
```

**First-time setup only:**
```bash
cd cal-server && ./scripts/setup.sh && ./scripts/get-api-key.sh
```

Cal.com API v2: `http://localhost:5555` | Swagger UI: `http://localhost:5555/docs` | OpenAPI JSON: `http://localhost:5555/docs-json`

## Tests

No linting tools are configured. Tests use XCTest.

```bash
# Run all tests
xcodebuild test -scheme SmaxBookings -destination 'platform=iOS Simulator,name=iPhone 15'

# Run single test class
xcodebuild test -scheme SmaxBookings -destination 'platform=iOS Simulator,name=iPhone 15' \
  -only-testing SmaxBookingsTests/CalAPIEndpointTests

# Run single test method
xcodebuild test -scheme SmaxBookings -destination 'platform=iOS Simulator,name=iPhone 15' \
  -only-testing SmaxBookingsTests/CalAPIEndpointTests/testMeEndpointPath
```

Test files are in `SmaxBookingsTests/`: `CalAPIEndpointTests`, `CalAPIErrorTests`, `ModelDecodingTests`, `DateFormattingTests`, `StringValidationTests`.

---

## Architecture

**Pattern:** MVVM with a centralized `ServiceContainer` for dependency injection.

### Request Flow

```
View → ViewModel → Service → CalAPIClient → CalAPIEndpoint
```

1. **`CalAPIEndpoint`** (enum) — Single source of truth for every API call. Each case encodes its path, HTTP method, API version header, query params, and request body. **Always add new endpoints here first.**
2. **`CalAPIClient`** (actor) — Thread-safe HTTP client. Reads credentials from `AuthenticationService`, builds URLRequests, decodes `APIResponse<T>` envelopes.
3. **Services** (`Sendable` classes) — One per domain. Each wraps `CalAPIClient.request()` calls.
4. **`ServiceContainer`** (`ObservableObject`) — Instantiates all services from a single `CalAPIClient`. Injected at the root as `@EnvironmentObject`.

### Adding a New API Endpoint

1. **Verify the endpoint exists** in the live Cal.com docs (`http://localhost:5555/docs`) — v2 API coverage is incomplete.
2. Add a case to `CalAPIEndpoint` with `path`, `method`, `apiVersion`, `queryItems`, `body()`.
3. Add a method to the relevant `*Service.swift`.
4. Expose it from the ViewModel.

### Authentication

`AuthenticationService` stores `baseURL` in `UserDefaults` and `apiKey` in Keychain (`KeychainHelper`). Root `ContentView` shows `OnboardingContentView` until `authService.isConfigured`.

### API Versioning

Cal.com v2 requires a `cal-api-version` header per endpoint. Version constants live in `Constants.APIVersion`:
- `bookings: "2024-08-13"`, `eventTypes: "2024-06-14"`, `schedules: "2024-06-11"`

### Tab Structure

5 tabs: Dashboard, Bookings, Events, Availability, More. More navigates to: Teams, Workflows, Webhooks, Out of Office, Calendars, Insights, Settings.

### Key Files

| File | Purpose |
|------|---------|
| `project.yml` | XcodeGen config — edit this, not the .xcodeproj |
| `SmaxBookings/Networking/CalAPIEndpoint.swift` | All API endpoints — single source of truth |
| `SmaxBookings/Networking/CalAPIClient.swift` | HTTP client (actor) |
| `SmaxBookings/Services/ServiceContainer.swift` | DI container |
| `SmaxBookings/App/ContentView.swift` | App root / auth gate |
| `SmaxBookings/Utilities/Constants.swift` | API versions, timeouts, Keychain keys |

---

## Lessons Learned (Cross-Session)

These are mistakes made in previous sessions. Do not repeat them.

| # | Lesson | Date |
|---|--------|------|
| 1 | XcodeGen: test targets must be **explicitly defined** in `project.yml` with `type: bundle.unit-test` — referencing in scheme `testTargets:` alone fails validation | 2026-03-05 |
| 2 | `InsightsData.swift` model exists in `Models/` but is unused — grep before creating new models | 2026-03-05 |
| 3 | All 23 untracked Swift files are production-ready, not WIP | 2026-03-05 |
| 4 | Docker build of `calcom-api` fails on Apple Silicon (ARM64). Use pre-built dist at `~/cal.com/apps/api/v2/dist/`. Only `database` + `redis` containers are needed. | 2026-03-06 |
| 5 | Cal.com API OpenAPI spec is at `/docs-json`, **not** `/api-json` (which returns empty). 174 endpoints confirmed live. | 2026-03-06 |
| 6 | Always `lsof -i :5555` before starting the API — an existing process (from a previous session) may already be running | 2026-03-06 |

> Add new lessons here and in the relevant `.tasks/*/LESSONS.md` file when you make mistakes.

---

## Working With Gemini

If Gemini has been working on this codebase, check `GEMINI.md` for its session notes. Both AI agents share the `.tasks/` system. If a task was started by Gemini, read its progress log before continuing.
