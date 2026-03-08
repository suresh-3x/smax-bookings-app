# Task: Cal.com Web → iOS Feature Parity

**Status:** IN_PROGRESS
**Created:** 2026-03-05
**Last Updated:** 2026-03-06
**Owner:** Claude
**Priority:** P1 (high)

## Goal

Every Cal.com feature accessible via the v2 API should have corresponding iOS UI. The app should be a full-featured mobile companion to the Cal.com web dashboard.

## Live API Verification (2026-03-06)

API confirmed live at `http://localhost:5555` (PID 71990, started from `~/cal.com`).
Swagger UI: `http://localhost:5555/docs` | OpenAPI JSON: `http://localhost:5555/docs-json`
**Total endpoints in live API: 174**

## Acceptance Criteria

- [ ] Profile: PATCH /v2/me — edit name, timezone, etc.
- [ ] Teams: Full CRUD — POST/PATCH/DELETE /v2/teams + member management
- [ ] Team Event Types: CRUD on /v2/teams/{teamId}/event-types
- [ ] Calendars: connect/disconnect (POST /v2/calendars/{cal}/disconnect), selected-calendars toggle
- [ ] Conferencing: connect/disconnect video apps (Zoom, Google Meet) via /v2/conferencing
- [ ] Workflows: workflow_id edit should include step editing (currently metadata-only)
- [ ] Out of Office: PATCH support via /v2/organizations/{orgId}/users/{userId}/ooo/{oooId}
- [ ] Destination Calendar: PUT /v2/destination-calendars — set where bookings are created
- [ ] Insights: date range filtering; fix 100-booking cap
- [ ] Booking advanced: mark-absent, reassign, update location (PATCH .../location)
- [ ] Event Type webhooks: per-event-type webhook management
- [ ] Event Type private links: generate/manage private booking links
- [ ] Slot reservations: reserve + release slots (POST /v2/slots/reservations)

## Sub-tasks by Priority

### P0 — Already in app, verified endpoints exist ✅
All core CRUD for: bookings (list/get/cancel/confirm/decline/reschedule), event types, schedules, webhooks (user-level), out-of-office (create/list/delete), calendars (list/busy-times).

### P1 — High Impact, Endpoint Confirmed in Live API

- [ ] **[T1] Teams Full CRUD**
  - `POST /v2/teams` — create team
  - `PATCH /v2/teams/{teamId}` — update team name/slug/logo
  - `DELETE /v2/teams/{teamId}` — delete team
  - `POST /v2/teams/{teamId}/memberships` — add member
  - `DELETE /v2/teams/{teamId}/memberships/{membershipId}` — remove member
  - `PATCH /v2/teams/{teamId}/memberships/{membershipId}` — change role
  - `POST /v2/teams/{teamId}/invite` — invite by email
  - Files: add `TeamsFormView`, `TeamFormViewModel`, extend `TeamsService`, extend `CalAPIEndpoint`

- [ ] **[T2] Profile Edit**
  - `PATCH /v2/me` — confirmed in live API
  - Fields: name, timeZone, timeFormat, weekStart, locale, avatar
  - Files: add edit form to `SettingsView`/`ProfileViewModel`, extend `UserService`

- [ ] **[T3] Booking Advanced Actions**
  - `POST /v2/bookings/{uid}/mark-absent` — mark attendee no-show
  - `POST /v2/bookings/{uid}/reassign` — reassign to auto host
  - `PATCH /v2/bookings/{uid}/location` — change meeting location
  - Files: add actions to `BookingDetailView` + `BookingDetailViewModel`

- [ ] **[T4] Conferencing App Management**
  - `GET /v2/conferencing` — list connected video apps
  - `POST /v2/conferencing/{app}/connect` — connect Zoom/Google Meet/etc
  - `DELETE /v2/conferencing/{app}/disconnect` — disconnect
  - `POST /v2/conferencing/{app}/default` — set default
  - New section in More menu: "Video Apps"
  - Files: new `ConferencingService`, `ConferencingViewModel`, `ConferencingView`

- [ ] **[T5] Calendar Connect/Disconnect**
  - `GET /v2/calendars/{calendar}/connect` — get OAuth URL
  - `POST /v2/calendars/{calendar}/disconnect` — disconnect calendar
  - `POST /v2/selected-calendars` / `DELETE /v2/selected-calendars` — toggle calendar selection
  - `PUT /v2/destination-calendars` — set where bookings land
  - Files: extend `CalendarsView`, `CalendarsViewModel`, `CalendarsService`

### P2 — Medium Impact

- [ ] **[T6] Team Event Types**
  - CRUD on `/v2/teams/{teamId}/event-types`
  - Add team event type section inside TeamDetailView
  - Files: extend `TeamsService`, add `TeamEventTypesView`

- [ ] **[T7] Per-Event-Type Webhooks**
  - `POST/GET/DELETE /v2/event-types/{id}/webhooks`
  - Add webhook tab in `EventTypeDetailView`

- [ ] **[T8] Event Type Private Links**
  - `POST /v2/event-types/{id}/private-links`
  - `GET /v2/event-types/{id}/private-links`
  - `DELETE /v2/event-types/{id}/private-links/{linkId}`
  - Shareable private booking URLs per event type

- [ ] **[T9] Slot Reservations**
  - `POST /v2/slots/reservations` — hold a slot
  - `DELETE /v2/slots/reservations/{uid}` — release
  - Wire into rescheduling flow in `BookingDetailView`

- [ ] **[T10] Out of Office Edit**
  - `PATCH /v2/organizations/{orgId}/users/{userId}/ooo/{oooId}` — edit entry
  - Requires orgId lookup — add to `OutOfOfficeView` edit button

- [ ] **[T11] Workflow Step Editing**
  - `PATCH /v2/workflows/{id}` — confirmed, update `UpdateWorkflowRequest` to include full steps array
  - Files: `WorkflowFormViewModel`, `WorkflowFormView`

### P3 — Nice to Have

- [ ] **[T12] Insights Date Range** — Add date range picker to InsightsView
- [ ] **[T13] Insights Cap Fix** — Paginate booking fetches; don't hardcode `take: 100`
- [ ] **[T14] InsightsData model** — Wire up the unused `InsightsData.swift` model
- [ ] **[T15] Booking Recordings/Transcripts** — View Cal Video session artifacts
- [ ] **[T16] API Key Refresh** — `POST /v2/api-keys/refresh` — rotate key in Settings

## Not Feasible via v2 API (Org-level or Platform features)

These exist in the API but require org admin role or enterprise plan:
- Organization management (nested orgs, delegation credentials)
- Routing forms (ESSENTIALS plan)
- Org-level attributes and roles
- Team-level Stripe/billing connect

## Progress Log

### 2026-03-05 (Claude)
- Completed full feature audit via code analysis
- Identified 11 sub-tasks across 3 priority levels

### 2026-03-06 (Claude)
- Started live API server at `http://localhost:5555` using pre-built dist from `~/cal.com`
- DB and Redis running via Docker (calcom-db, calcom-redis)
- Fetched full OpenAPI spec: 174 endpoints confirmed live
- CONFIRMED: `PATCH /v2/me` exists — profile edit is feasible (T2)
- CONFIRMED: `POST /v2/teams` exists — teams CRUD fully supported (T1)
- CONFIRMED: `POST /v2/conferencing/{app}/connect` exists — new Conferencing feature (T4)
- CONFIRMED: `PATCH /v2/bookings/{uid}/location` and `mark-absent`, `reassign` — booking actions (T3)
- CONFIRMED: `POST/DELETE /v2/selected-calendars` — calendar toggle feasible (T5)
- RESOLVED BLOCKER: T1 and T9 (profile edit) both confirmed — no longer blocked
- Updated all sub-tasks with exact API paths

### 2026-03-08 (Claude)
- Rewrote `cal-server/docker-compose.yml`: removed calcom, calcom-api, mailhog, studio; kept database + redis + new redis-ui (RedisInsight)
- Created `cal-server/scripts/start-api.sh`: sources .env, checks if API already running, starts natively
- Updated `cal-server/scripts/setup.sh`: removed mailhog/calcom references, calls start-api.sh
- Updated `cal-server/README.md`: added M4 Mac Note section, removed obsolete services table entries
- Updated `cal-server/.env.example`: added REDIS_UI_PORT, removed WEB_PORT/MAILHOG_*/STUDIO_PORT, removed email section
- Ran iOS tests: **106/106 passed** on iPhone 16 simulator (iOS 18.4)
- **P1 gap analysis** (see below)

## Blockers

None. All previously blocked items resolved via live API verification.

## Notes

- API server start command (run from ~/cal.com, requires DB+Redis running):
  ```
  cd /Users/suresh-3x/Work/smax-bookings-app/cal-server && docker compose up -d database redis
  cd ~/cal.com && DATABASE_URL="postgresql://calcom:calcom_secret_change_me@localhost:5432/calendso" DATABASE_READ_URL="..." DATABASE_DIRECT_URL="..." REDIS_URL="redis://localhost:6379" NEXTAUTH_SECRET="..." JWT_SECRET="..." CALENDSO_ENCRYPTION_KEY="..." CALCOM_SERVICE_ACCOUNT_ENCRYPTION_KEY="..." API_PORT=5555 NODE_ENV=production node apps/api/v2/dist/apps/api/v2/src/main.js
  ```
  Or: the existing process (PID 71990) running from Sun may still be up — check with `lsof -i :5555`
- Docker build of calcom-api image fails due to yarn install error on ARM64 (Apple Silicon) — use the pre-built dist instead
- Full endpoint list: `curl http://localhost:5555/docs-json | python3 -c "import sys,json; d=json.load(sys.stdin); [print(m.upper(),p) for p,ms in sorted(d['paths'].items()) for m in ms if m in ['get','post','patch','delete']]"`
