# Architectural Decisions — Feature Parity Task

## Decision Log

### 2026-03-05 — Audit Methodology
**Decision:** Use live code audit (read all services + endpoints + views) rather than relying on documentation.
**Reason:** The codebase had untracked files not visible in git status; reading source was the only reliable way to know what was implemented.
**Outcome:** Found 33 defined API endpoints, 11 services, complete CRUD for 5 features.

### 2026-03-05 — Do NOT Add New API Endpoints Without Verifying Against Live Server
**Decision:** Before implementing any new API call, verify the endpoint exists in the self-hosted Cal.com API docs.
**Reason:** Cal.com v2 API is incomplete compared to v1. Some expected endpoints (profile update, team create) may not be exposed.
**How to verify:** Run `docker compose up -d` in cal-server/, then check http://localhost:5555/docs.
**Do not assume:** Don't assume an endpoint exists because the Cal.com web UI has a feature — web may use internal APIs not exposed in v2.

### 2026-03-05 — Keep CalAPIEndpoint.swift as Single Source of Truth
**Decision:** All API endpoint definitions belong in `CalAPIEndpoint.swift` (the enum). Never hardcode URLs in services or view models.
**Reason:** This is the established pattern. Violating it causes hard-to-find URL bugs and bypasses the API version header logic.

### 2026-03-05 — Follow Existing Request/Response Model Pattern
**Decision:** For each new API call, create typed `*Request` and/or decode into existing `*` model structs. Use `AnyCodable` for dynamic fields.
**Reason:** The codebase has a consistent pattern. New code should look identical to existing code.

### 2026-03-05 — Insights: Keep Workaround Until Cal.com Exposes Analytics API
**Decision:** The 4× booking fetch workaround for Insights stays until Cal.com v2 exposes a dedicated analytics endpoint.
**Reason:** No analytics endpoint exists in v2. Fetching 4× in parallel is acceptable for small accounts. For large accounts, fix the 100-cap issue first (T7).
