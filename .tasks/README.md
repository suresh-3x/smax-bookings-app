# .tasks/ — Persistent Task Tracking

Each subdirectory is a named task. AI agents (Claude, Gemini) read/write these files to preserve state across sessions.

## Directory Structure

```
.tasks/
├── README.md                  ← This file
├── _templates/
│   └── TASK_TEMPLATE.md       ← Template for new tasks
└── <task-name>/
    ├── TASK.md                ← Task definition, status, progress
    ├── DECISIONS.md           ← Architectural/implementation decisions made
    ├── LESSONS.md             ← Mistakes made + what to do differently
    └── context/               ← Any generated artifacts, notes, research
```

## Task Statuses

- `OPEN` — Not started
- `IN_PROGRESS` — Actively being worked on
- `BLOCKED` — Waiting on something (documented in TASK.md)
- `REVIEW` — Implementation done, needs human review
- `DONE` — Complete

## Rules for AI Agents

1. **Always read TASK.md first** before working on a task
2. **Update TASK.md progress** at the end of every session
3. **Log decisions** in DECISIONS.md — never make the same architectural call twice without checking
4. **Log mistakes** in LESSONS.md immediately when discovered — future agents must read this before starting
5. **Never assume context** — if a task file says "BLOCKED: waiting for X", ask the user about X
6. **Atomic updates** — update task status when starting AND when stopping work
