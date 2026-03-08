.DEFAULT_GOAL := help
SHELL         := /bin/bash

CAL_SERVER_DIR := cal-server
# Target simulator: iPhone 16, iOS 18.4
SIMULATOR      := platform=iOS Simulator,OS=18.4,name=iPhone 16

# ── Help ──────────────────────────────────────────────────────────────────────
.PHONY: help
help:
	@echo ""
	@echo "  Smax Bookings — Available commands"
	@echo ""
	@echo "  iOS App"
	@echo "    make gen          Regenerate Xcode project from project.yml"
	@echo "    make build        Build the iOS app (Debug)"
	@echo "    make test         Run all unit tests"
	@echo "    make test-class   Run one test class  (CLASS=CalAPIEndpointTests)"
	@echo ""
	@echo "  Cal Server"
	@echo "    make up           Start Docker services (DB, Redis, Cal.com Web)"
	@echo "    make api          Start Cal.com API v2 natively on port 5555"
	@echo "    make start        up + api (full stack)"
	@echo "    make down         Stop Docker services"
	@echo "    make logs         Follow Docker logs"
	@echo "    make ps           Show Docker service status"
	@echo "    make reset        Stop + delete all data volumes"
	@echo ""
	@echo "  Setup"
	@echo "    make setup        First-time setup (generates secrets, starts stack)"
	@echo "    make api-key      Generate a Cal.com API key"
	@echo "    make api-check    Check if API is running on port 5555"
	@echo ""

# ── iOS App ───────────────────────────────────────────────────────────────────
.PHONY: gen
gen:
	xcodegen

.PHONY: build
build: gen
	xcodebuild -scheme SmaxBookings -configuration Debug build \
	  -destination '$(SIMULATOR)' \
	  -project SmaxBookings.xcodeproj | xcpretty 2>/dev/null || \
	xcodebuild -scheme SmaxBookings -configuration Debug build \
	  -destination '$(SIMULATOR)' \
	  -project SmaxBookings.xcodeproj

.PHONY: test
test: gen
	xcodebuild test -scheme SmaxBookings \
	  -destination '$(SIMULATOR)' \
	  -project SmaxBookings.xcodeproj | xcpretty 2>/dev/null || \
	xcodebuild test -scheme SmaxBookings \
	  -destination '$(SIMULATOR)' \
	  -project SmaxBookings.xcodeproj

.PHONY: test-class
test-class: gen
	@[ -n "$(CLASS)" ] || { echo "Usage: make test-class CLASS=CalAPIEndpointTests"; exit 1; }
	xcodebuild test -scheme SmaxBookings \
	  -destination '$(SIMULATOR)' \
	  -project SmaxBookings.xcodeproj \
	  -only-testing SmaxBookingsTests/$(CLASS)

# ── Cal Server ────────────────────────────────────────────────────────────────
.PHONY: up
up:
	cd $(CAL_SERVER_DIR) && docker compose up -d

.PHONY: api
api:
	cd $(CAL_SERVER_DIR) && ./scripts/start-api.sh

.PHONY: start
start: up api

.PHONY: down
down:
	cd $(CAL_SERVER_DIR) && docker compose down

.PHONY: logs
logs:
	cd $(CAL_SERVER_DIR) && docker compose logs -f

.PHONY: ps
ps:
	cd $(CAL_SERVER_DIR) && docker compose ps

.PHONY: reset
reset:
	cd $(CAL_SERVER_DIR) && docker compose down -v

# ── Setup ─────────────────────────────────────────────────────────────────────
.PHONY: setup
setup:
	cd $(CAL_SERVER_DIR) && ./scripts/setup.sh

.PHONY: api-key
api-key:
	cd $(CAL_SERVER_DIR) && ./scripts/get-api-key.sh

.PHONY: api-check
api-check:
	@lsof -i :5555 -sTCP:LISTEN -t >/dev/null 2>&1 \
	  && echo "Cal.com API is running on port 5555 (PID: $$(lsof -i :5555 -sTCP:LISTEN -t))" \
	  || echo "Cal.com API is NOT running. Start with: make api"
