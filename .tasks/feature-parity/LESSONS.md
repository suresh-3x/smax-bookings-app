# Lessons Learned — Feature Parity Task

## Mistakes & What To Do Differently

_(AI agents: READ THIS BEFORE STARTING ANY WORK ON THIS TASK)_

### 2026-03-05 — Untracked Files Are Production-Ready
**Mistake (avoided):** Almost committed only the tracked files assuming untracked files were WIP.
**Reality:** All 23 untracked files (models, services, viewmodels, views) are complete and production-quality.
**Lesson:** Always run `git status` and inspect untracked files before assuming they're incomplete. Check for obvious placeholders/TODOs first.

### 2026-03-05 — Don't Assume API Endpoint Coverage Based on Feature Existence
**Mistake (potential):** If Teams list works, it's tempting to assume create/update also work.
**Reality:** Teams service only has `fetchTeams()` and `getTeam()`. No create/update endpoints are defined.
**Lesson:** Always read `CalAPIEndpoint.swift` fully before assuming an API operation exists.

### 2026-03-05 — InsightsData.swift Model Exists But Is Unused
**Mistake (potential):** Creating a new InsightsData model because you can't find one.
**Reality:** `InsightsData.swift` exists but isn't wired up. `InsightsView` uses an inline `BookingStats` struct instead.
**Lesson:** Grep for existing models before creating new ones. Check `Models/` directory first.

### 2026-03-06 — Cal.com API Docker Image Builds Fail on Apple Silicon (ARM64)
**Mistake (encountered):** Tried `docker compose up -d` expecting all services to start including calcom-api.
**Reality:** The `calcom-api` service builds from source (`~/cal.com`) via Dockerfile. `yarn install` inside Docker fails on Apple Silicon (no matching arm64 manifest for some deps).
**Fix:** The API v2 has a **pre-built dist** at `~/cal.com/apps/api/v2/dist/apps/api/v2/src/main.js`. Run it directly with Node.js. DB + Redis can still run via Docker.
**Key command:** Start DB/Redis with `docker compose up -d database redis`, then start the API directly:
```bash
cd ~/cal.com && DATABASE_URL="..." node apps/api/v2/dist/apps/api/v2/src/main.js
```
**Env vars needed:** DATABASE_URL, DATABASE_READ_URL, DATABASE_WRITE_URL, DATABASE_DIRECT_URL, REDIS_URL, NEXTAUTH_SECRET, JWT_SECRET, CALENDSO_ENCRYPTION_KEY, CALCOM_SERVICE_ACCOUNT_ENCRYPTION_KEY, API_PORT=5555

### 2026-03-06 — The API Was Already Running (Check Before Starting)
**Mistake:** Tried to start a new API instance, got `EADDRINUSE: port 5555`.
**Reality:** An existing Node process (PID 71990) was already running the API, started from a previous session.
**Lesson:** Always `lsof -i :5555` before starting the API. If it's running, just use it.

### 2026-03-06 — OpenAPI Spec Is at /docs-json, Not /api-json
**Mistake:** Tried `/api-json` (returns empty `{paths:{}}`). The correct path is `/docs-json`.
**Verified:** `curl http://localhost:5555/docs-json` returns 174 endpoints.

### 2026-03-05 — XcodeGen: Test Targets Must Be Explicitly Defined
**Mistake:** Removed the test target from project.yml assuming XcodeGen would auto-discover it.
**Reality:** XcodeGen requires explicit `bundle.unit-test` target definition in project.yml for the scheme reference to be valid.
**Lesson:** When referencing a test target in a scheme's `testTargets`, that target must be defined in `targets:` in project.yml.
**Fix Applied:** Added `SmaxBookingsTests` target block with `type: bundle.unit-test`, `dependencies: [SmaxBookings]`.
