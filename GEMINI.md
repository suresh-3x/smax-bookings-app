# GEMINI.md

This file provides guidance to Gemini when working with code in this repository.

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

**Rule:** Read `TASK.md` + `LESSONS.md` for any active task before writing code. Log your progress and any new lessons at the end of each session.

---

## Project Overview

**SmaxBookings** — iOS app (SwiftUI, iOS 17+) connecting to a self-hosted Cal.com backend via Cal.com API v2.

Two components:
- **`SmaxBookings/`** — iOS app (Swift, XcodeGen, `project.yml`)
- **`cal-server/`** — Docker Compose (Cal.com, PostgreSQL, Redis, MailHog, Prisma Studio)

## Build & Run

**Prerequisites:** XcodeGen (`brew install xcodegen`)

```bash
# Regenerate Xcode project after editing project.yml
xcodegen

# Build
xcodebuild -scheme SmaxBookings -configuration Debug build

# Open in Xcode
open SmaxBookings.xcodeproj
```

**Cal-server:**
```bash
# Start DB + Redis (Docker works fine for these)
cd cal-server && docker compose up -d database redis

# IMPORTANT: calcom-api Docker build fails on Apple Silicon (ARM64)
# Use the pre-built dist instead:
lsof -i :5555  # Check if already running first
cd ~/cal.com && DATABASE_URL="postgresql://calcom:<password>@localhost:5432/calendso" \
  DATABASE_READ_URL="$DATABASE_URL" DATABASE_WRITE_URL="$DATABASE_URL" \
  DATABASE_DIRECT_URL="$DATABASE_URL" REDIS_URL="redis://localhost:6379" \
  NEXTAUTH_SECRET="..." JWT_SECRET="..." CALENDSO_ENCRYPTION_KEY="..." \
  CALCOM_SERVICE_ACCOUNT_ENCRYPTION_KEY="..." API_PORT=5555 NODE_ENV=production \
  node apps/api/v2/dist/apps/api/v2/src/main.js
# Credentials are in: /Users/suresh-3x/Work/smax-bookings-app/cal-server/.env
```

Services: API v2 at `http://localhost:5555` | Swagger UI: `http://localhost:5555/docs` | OpenAPI JSON: `http://localhost:5555/docs-json` (174 endpoints)

## Tests

```bash
xcodebuild test -scheme SmaxBookings -destination 'platform=iOS Simulator,name=iPhone 15'
# Single class: -only-testing SmaxBookingsTests/CalAPIEndpointTests
# Single method: -only-testing SmaxBookingsTests/CalAPIEndpointTests/testMeEndpointPath
```

---

## Architecture

**Pattern:** MVVM + centralized DI via `ServiceContainer`

### Request Flow

```
View → ViewModel → Service → CalAPIClient (actor) → CalAPIEndpoint (enum)
```

- **`CalAPIEndpoint.swift`** — enum with all API calls. Every new endpoint goes here. Encodes path, method, API version header, query params, body.
- **`CalAPIClient.swift`** — Swift `actor` for thread-safe HTTP. Decodes `APIResponse<T>` envelopes.
- **Services** — `Sendable` classes, one per domain. Wrap `apiClient.request()`.
- **`ServiceContainer`** — `ObservableObject` holding all services. Injected as `@EnvironmentObject` from root.

### Adding a New Feature

1. Check `http://localhost:5555/docs` — verify the API endpoint exists in v2
2. Add endpoint case to `CalAPIEndpoint.swift`
3. Add method to `*Service.swift`
4. Add ViewModel method
5. Wire into SwiftUI View

### Auth

- `baseURL` → `UserDefaults`
- `apiKey` → Keychain (`KeychainHelper`)
- Root gate: `ContentView` shows `OnboardingContentView` until `authService.isConfigured`

### Key Files

| File | Purpose |
|------|---------|
| `project.yml` | XcodeGen config — never edit .xcodeproj directly |
| `SmaxBookings/Networking/CalAPIEndpoint.swift` | All endpoints — source of truth |
| `SmaxBookings/Networking/CalAPIClient.swift` | HTTP actor |
| `SmaxBookings/Services/ServiceContainer.swift` | DI root |
| `SmaxBookings/Utilities/Constants.swift` | API versions, keychain keys |

---

## Lessons Learned (Cross-Session)

| # | Lesson | Date |
|---|--------|------|
| 1 | XcodeGen: test targets must be **explicitly defined** in `project.yml` with `type: bundle.unit-test`. Referencing in scheme `testTargets:` alone causes validation error. | 2026-03-05 |
| 2 | `InsightsData.swift` exists in `Models/` but is unused. `InsightsView` uses inline `BookingStats`. Don't create a duplicate. | 2026-03-05 |
| 3 | 23 untracked Swift files are production-ready (not WIP). Check content before assuming incomplete. | 2026-03-05 |
| 4 | **Docker calcom-api build fails on Apple Silicon (ARM64)** — `yarn install` fails in Docker. Use pre-built dist at `~/cal.com/apps/api/v2/dist/apps/api/v2/src/main.js` with Node.js directly. | 2026-03-06 |
| 5 | Cal.com OpenAPI spec is at `/docs-json` (174 endpoints), **not** `/api-json` (returns empty). | 2026-03-06 |
| 6 | Always `lsof -i :5555` before starting the API — a previous session's process may already own the port. | 2026-03-06 |

> Add new lessons here AND in `.tasks/<task-name>/LESSONS.md` whenever you make a mistake.

---

## Working With Claude

If Claude has been working on this codebase, check `CLAUDE.md` for its session notes. Both agents share the `.tasks/` system — always check task progress logs before duplicating work.

## Session Handoff Protocol

When ending a session where you've made progress on a task:
1. Update `.tasks/<task-name>/TASK.md` — change status, add progress log entry
2. Add any new decisions to `DECISIONS.md`
3. Add any mistakes to `LESSONS.md`
4. Note any blockers clearly
