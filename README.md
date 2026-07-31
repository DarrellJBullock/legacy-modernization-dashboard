# AcmeOps :: Legacy Modernization Dashboard

A ColdFusion-to-React modernization case study — a synthetic internal operations platform (AcmeOps) that shows how a legacy CFML application can be incrementally modernized into an API-driven React experience without a risky full rewrite.

## Portfolio angle

Built a ColdFusion-to-React modernization dashboard that refactors legacy CFML workflows into API-driven React experiences while preserving business logic, adding REST endpoints, role-based access, audit logging, migration tracking, and modern dashboard reporting.

## Problem statement

Many organizations still run ColdFusion/CFML applications that hold years of valuable, working business logic — but the UI is dated, there's no real API boundary, access control is coarse or nonexistent, and there's little to no audit trail. Rewriting from scratch is expensive and risky. This project demonstrates a lower-risk path: extract the business logic into a service layer, expose it through a REST-style API, and build a modern React frontend on top — while the legacy screens keep working, calling the exact same services, for as long as they're needed.

## Why ColdFusion modernization matters

CFML applications are still common in insurance, healthcare, government, and higher-ed back offices. They're rarely glamorous, but they're rarely *simple* to replace either — the business rules embedded in them took years to get right. The pragmatic modernization path is the "strangler fig" pattern used here: wrap and extract, don't rewrite and pray.

## Tech stack

| Layer | Technology |
|---|---|
| Legacy + API backend | ColdFusion/CFML (CommandBox + Lucee, Adobe ColdFusion-compatible) |
| Database | PostgreSQL 16 |
| Frontend | React 18, TypeScript, Vite, Tailwind CSS, React Router |
| Charts / icons | Recharts, lucide-react |
| Local orchestration | Docker Compose |
| CI | GitHub Actions |

## Architecture overview

```
┌─────────────────────┐        ┌──────────────────────────┐        ┌────────────────┐
│  React (Vite/TS)     │  HTTP  │  CFML backend (Lucee)     │  SQL   │  PostgreSQL     │
│  frontend/src         │───────▶│  backend/api/*.cfc        │───────▶│  legacy_modernization │
│  Vercel-ready          │       │  backend/services/*.cfc   │        │  (Docker locally,     │
│                        │       │  backend/legacy/*.cfm     │        │   hosted in prod)      │
└─────────────────────┘        └──────────────────────────┘        └────────────────┘
```

- **Legacy screens** (`backend/legacy/*.cfm`) are server-rendered CFML pages that look and behave like a real 2005-era internal admin tool.
- **Service layer** (`backend/services/*.cfc`) holds all business logic — ticket workflow, approvals, migration tracking, audit logging, exports, and role checks. Both the legacy screens and the modern API call into this same layer.
- **API layer** (`backend/api/*.cfc` + `backend/api/router.cfm`) exposes REST-style JSON endpoints consumed by the React app.
- **React frontend** (`frontend/src`) is the modern command-center UI, calling the API and gracefully falling back to labeled mock data if the API isn't reachable.

## Docker architecture

`docker-compose.yml` defines two services:

- **`postgres`** — Postgres 16, seeded automatically on first boot from `backend/sql/*.sql` (mounted into `/docker-entrypoint-initdb.d`).
- **`cfml-api`** — CommandBox + Lucee running the backend on port `8080`, connecting to `postgres` over the Docker network.

## ColdFusion backend explanation

This project uses **CommandBox + Lucee** (a free, open-source CFML engine) instead of Adobe ColdFusion, so the whole stack runs with just Docker — no license step required for a portfolio demo. The CFML source is written to be engine-portable (no Lucee-only syntax), so it can run on Adobe ColdFusion with minimal changes.

**Swapping in Adobe ColdFusion:** replace the base image in `backend/Dockerfile` with an official Adobe ColdFusion image (e.g. `adobecoldfusion/coldfusion`), update the datasource registration to match Adobe's admin API or `neo-datasource.xml`, and keep everything else — `Application.cfc`, `services/*.cfc`, `api/*.cfc`, `legacy/*.cfm` — unchanged.

Key files:
- `backend/Application.cfc` — wires up services at application start, routes `/api/*` requests to `api/router.cfm`.
- `backend/config/database.cfc` / `settings.cfc` — environment-driven configuration.
- `backend/api/router.cfm` — a small hand-rolled REST dispatcher (no framework dependency, so the "extract an API from legacy CFML" story stays visible).

## React frontend explanation

Vite + React Router + Tailwind CSS, structured around:
- `lib/api.ts` — typed fetch wrapper that calls the CFML API and transparently falls back to `lib/mockFallback.ts` (clearly labeled "Fallback mode" in the UI) if the backend isn't running.
- `hooks/useRole.ts` — demo role-switching context, mirrored server-side by `RoleService.cfc`.
- `components/ui/*` — design-system primitives (cards, tables, badges, app shell).
- `components/{dashboard,tickets,modernization,audit,api}/*` — feature-specific components.
- `routes/*` — one file per page, matching the sidebar navigation.

## PostgreSQL data model

Defined in `backend/sql/001_schema.sql`, seeded in `002_seed.sql`, with dashboard-facing aggregate views in `003_views.sql` and query-pattern indexes in `004_indexes.sql`.

Tables: `roles`, `departments`, `users`, `tickets`, `ticket_comments`, `approvals`, `audit_events`, `migration_items`, `feature_parity_items`, `technical_debt_items`, `api_endpoints`, `sla_metrics`.

Views: `v_ticket_summary`, `v_sla_compliance`, `v_migration_progress`, `v_legacy_risk_score`, `v_technical_debt_score`, `v_recent_audit_events`, `v_feature_parity_summary`.

All data is synthetic — no real company or user data.

## Legacy screens

Server-rendered, intentionally dated CFML under `backend/legacy/`, each banner-labeled "Legacy CFML screen, preserved for modernization comparison.":

- `tickets.cfm` — ticket queue
- `ticketDetail.cfm` — ticket detail + inline status update
- `approvals.cfm` — approval queue with inline approve/reject
- `users.cfm` — user directory (raw `role_id`, no access summary)
- `reports.cfm` — SLA + technical debt report, with a CSV export tightly coupled to the template (a documented technical debt item)

## Modern React screens

| Route | Purpose |
|---|---|
| `/` | Dashboard — KPIs, SLA, migration snapshot, legacy risk score, recent audit activity |
| `/tickets`, `/tickets/:id` | Modern ticket queue + detail |
| `/approvals` | Approval workflow with decision actions |
| `/users` | User directory with role badges |
| `/legacy-compare` | Side-by-side legacy vs modern comparison + feature parity matrix |
| `/migration` | Migration tracker with status board, risk filters, progress chart |
| `/tech-debt` | Technical debt scorecard |
| `/audit-log` | Full audit log with filtering |
| `/api-explorer` | Endpoint catalog with sample responses |
| `/about` | Project story, architecture, roadmap |

## REST-style API layer

All endpoints live under `backend/api/`, dispatched via `backend/api/router.cfm`. Full catalog (with legacy source and sample responses) is browsable live at `/api-explorer` in the React app, or in `backend/sql/002_seed.sql` (`api_endpoints` table).

```
GET  /api/health
GET  /api/dashboard
GET  /api/tickets
GET  /api/tickets/{id}
POST /api/tickets/{id}/status
GET  /api/approvals
POST /api/approvals/{id}/decision
GET  /api/users
GET  /api/migration
POST /api/migration/{id}/status
GET  /api/feature-parity
GET  /api/technical-debt
GET  /api/audit
GET  /api/endpoints
POST /api/export
```

Demo role and user context are passed via `X-AcmeOps-Role` / `X-AcmeOps-User-Id` headers (no real auth — this is a demo).

## Migration tracker

`/migration` in the React app, backed by `migration_items` + `MigrationService.cfc`. Tracks each legacy screen/capability's modernization status (`Not Started` → `In Progress` → `Blocked`/`Ready for Review` → `Completed`), owner, target date, risk level, and percent complete. Status changes are audit-logged via `MIGRATION_STATUS_CHANGED`.

## Feature parity matrix

`/legacy-compare`, backed by `feature_parity_items`. Every feature is marked `Parity`, `Improved`, `Gap`, or `Planned` relative to its legacy equivalent — an honest accounting of what's actually done, not just "migrated."

## Technical debt dashboard

`/tech-debt`, backed by `technical_debt_items`. Each item has severity, business impact, a concrete recommendation, estimated effort in days, and a refactor priority — the kind of register a real modernization lead would keep.

## Audit logging

Every sensitive action is logged via `AuditService.cfc` to `audit_events`, covering: `TICKET_VIEWED`, `TICKET_UPDATED`, `APPROVAL_CHANGED`, `ROLE_CHANGED`, `LEGACY_PAGE_VIEWED`, `MODERN_PAGE_VIEWED`, `API_ENDPOINT_CALLED`, `EXPORT_CREATED`, `ACCESS_DENIED`, `MIGRATION_STATUS_CHANGED`. Browsable at `/audit-log`.

## Role-based access demo

Seven demo roles (Admin, Engineering Manager, Legacy Maintainer, Modernization Lead, Support Agent, Auditor, Read Only), each with a defined module permission set in `RoleService.cfc` (backend) and mirrored in `lib/roles.ts` (frontend). Switch roles from the top-right role switcher in the app to see navigation and access change live — the API independently re-checks every request, so it's not just a hidden nav link.

## Local setup

**Prerequisites:** Docker Desktop, Node.js 20+.

```bash
cp .env.example .env
docker compose up -d
```

This starts Postgres (seeded automatically on first boot) and the CFML API on `http://localhost:8080`.

```bash
npm run frontend:install
npm run frontend:dev
```

Open `http://localhost:5173`. If the API isn't reachable yet, the dashboard runs in clearly-labeled **fallback mode** using bundled mock data — the UI stays demoable even without Docker running.

Useful commands (from the repo root, via root `package.json`):

```bash
npm run db:up          # start just postgres
npm run db:down        # stop everything
npm run db:reset        # wipe volumes and reseed postgres
npm run backend:logs    # tail the cfml-api container logs
npm run backend:shell   # shell into the cfml-api container
```

To browse the legacy CFML screens directly: `http://localhost:8080/legacy/tickets.cfm`.

## Production hosting notes

- **React frontend** → deploy to **Vercel**. Set `VITE_API_BASE_URL` to your deployed CFML API's `/api` URL in Vercel's environment variables.
- **ColdFusion backend** → deploy `backend/Dockerfile` as a container to Render, Railway, Fly.io, AWS, Azure, or any container-capable host. Set `POSTGRES_*`, `CORS_ALLOW_ORIGIN`, and `CF_ENV=production`.
- **PostgreSQL** → use a hosted provider (e.g. Neon, Supabase, RDS, Cloud SQL) in production; run the `backend/sql/*.sql` migrations against it once.
- Local development always uses Docker Compose, as described above.

## Screenshots

**Dashboard** — KPIs, SLA compliance, migration snapshot, legacy risk score, and recent audit activity.
![Modernization Command Center dashboard](docs/screenshots/dashboard.png)

**Ticket Queue** — searchable, filterable, with SLA breach indicators.
![Ticket queue table](docs/screenshots/tickets.png)

**Ticket Detail** — comments, approval state, and an audit-logged status update panel.
![Ticket detail view](docs/screenshots/ticket-detail.png)

**Migration Tracker** — status board, risk filters, and live progress chart.
![Migration tracker with progress donut chart](docs/screenshots/migration-tracker.png)

**Legacy vs Modern** — side-by-side before/after comparison per screen.
![Legacy vs modern comparison](docs/screenshots/legacy-compare.png)

**Legacy CFML screen** — the actual server-rendered `legacy/tickets.cfm`, preserved as-is for comparison.
![Legacy CFML ticket queue screen](docs/screenshots/legacy-cfml-screen.png)

## Resume bullet

> Built a ColdFusion-to-React modernization dashboard using a Dockerized CFML backend, React, TypeScript, PostgreSQL, REST-style APIs, migration tracking, role-based access, audit logging, and side-by-side legacy vs modern workflow comparison.

## Future roadmap

- Token-based auth (JWT/OAuth) to replace session-only auth in the legacy app (tracked as a `Critical`-risk migration item).
- TestBox coverage for the service layer (starter guide in `backend/tests/README.md`).
- Real-time SLA metrics pipeline (currently monthly rollups only).
- Email notifications for approval decisions.
- Full legacy screen decommission once feature parity hits 100%.

## Notable assumptions & placeholders

Documented here per project convention — these are reasonable defaults made to keep the MVP buildable without blocking on external decisions:

- **CFML engine**: CommandBox + Lucee instead of licensed Adobe ColdFusion (swap instructions above).
- **Auth**: session-based demo roles via `X-AcmeOps-Role` header, not real authentication — this is a demo, not a production auth system.
- **Data**: 100% synthetic, generated for this project. No real company or user data anywhere.
- **Screenshots section**: placeholder — add real screenshots before sharing this as a portfolio link.
