# Legacy Modernization Dashboard, Claude Code Instructions

## Project

Project name:
legacy-modernization-dashboard

Build a portfolio-ready ColdFusion-to-React modernization showcase.

Portfolio angle:
Built a ColdFusion-to-React modernization dashboard that refactors legacy CFML workflows into API-driven React experiences while preserving business logic, adding REST endpoints, role-based access, audit logging, migration tracking, and modern dashboard reporting.

## Default Claude behavior

Do not ask clarifying questions unless blocked.
Make reasonable assumptions, document them, and continue building.
Batch any required questions into one list before coding.
Do not stop after planning.
Create the plan, then implement it.
Build a working MVP first, then polish.
Prefer progress over waiting for small decisions.
Use placeholders where details are missing.
Document placeholders clearly in the README and source comments.

## Core architecture

Use:
- ColdFusion or CFML-compatible backend
- Dockerized CFML runtime
- PostgreSQL database
- React frontend
- TypeScript
- Tailwind CSS
- Vite
- REST-style API endpoints
- SQL migrations
- Synthetic business data
- Audit logging
- Role-based demo views

React frontend should be Vercel-ready.
ColdFusion backend should run in Docker.
PostgreSQL should run in Docker locally.

## Modernization story

This project should clearly show:
- legacy CFML screens
- modern React replacement screens
- shared business workflows
- API extraction strategy
- migration status tracking
- feature parity comparison
- technical debt reduction
- audit logging improvement
- role-based access improvement
- cleaner dashboard reporting

Do not build only a CRUD app.
Build a modernization case study.

## Business domain

Use a synthetic internal operations platform called AcmeOps.

AcmeOps manages:
- support tickets
- internal requests
- department workflows
- approvals
- SLA tracking
- users
- audit events
- migration tasks
- modernization risks

No real company data.
No real user data.
No secrets.

## Demo roles

Create:
- Admin
- Engineering Manager
- Legacy Maintainer
- Modernization Lead
- Support Agent
- Auditor
- Read Only

Role behavior:
Admin sees everything.
Engineering Manager sees dashboards, risks, migration status, and reports.
Legacy Maintainer sees legacy screens and backend workflow details.
Modernization Lead sees migration tracker, feature parity, risks, and roadmap.
Support Agent sees tickets and approvals.
Auditor sees audit logs and access history.
Read Only sees summary dashboards only.

## Backend expectations

Create ColdFusion or CFML files for:
- legacy pages
- API endpoints
- services
- models
- database access
- audit logging
- role checks
- exports
- migration tracking

Prefer clean service-layer structure.

Keep business logic in services, not directly in page templates.

## Frontend expectations

Create a polished React dashboard with:
- dark professional UI
- modernization command center feel
- KPI cards
- clean tables
- side-by-side legacy vs modern comparison
- migration tracker
- feature parity matrix
- technical debt scorecard
- audit log
- API explorer
- responsive layout
- accessible contrast

Avoid a generic UI.

## Database expectations

Use PostgreSQL.

Create tables for:
- users
- roles
- tickets
- ticket_comments
- approvals
- departments
- audit_events
- migration_items
- feature_parity_items
- technical_debt_items
- api_endpoints
- sla_metrics

Use SQL migrations.
Use seed data.
Use indexes where useful.
Use views for dashboard summaries.

## Audit logging

Track:
- TICKET_VIEWED
- TICKET_UPDATED
- APPROVAL_CHANGED
- ROLE_CHANGED
- LEGACY_PAGE_VIEWED
- MODERN_PAGE_VIEWED
- API_ENDPOINT_CALLED
- EXPORT_CREATED
- ACCESS_DENIED
- MIGRATION_STATUS_CHANGED

## UI direction

Build a polished modernization command center.

Visual style:
- dark mode
- professional enterprise feel
- subtle blue, purple, and teal accents
- glass-like dashboard cards
- clean tables
- migration status badges
- risk indicators
- timeline elements
- modern app shell
- responsive mobile-first layout

Avoid a generic dashboard.

## Hosting notes

React frontend should be deployable to Vercel.
ColdFusion backend should be deployed as a Docker container on a container-capable host.
PostgreSQL should use a hosted database in production.
Local development should use Docker Compose.

## Environment

Create .env.example.

Use:

POSTGRES_DB=legacy_modernization
POSTGRES_USER=postgres
POSTGRES_PASSWORD=postgres
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/legacy_modernization
CFML_PORT=8080
VITE_API_BASE_URL=http://localhost:8080/api

Never create or commit a real .env file.

## README requirements

Create a professional portfolio-ready README.

Include:
- Project title
- Portfolio angle
- Problem statement
- Why ColdFusion modernization matters
- Tech stack
- Architecture overview
- Docker architecture
- ColdFusion backend explanation
- React frontend explanation
- PostgreSQL data model
- Legacy screens
- Modern React screens
- REST-style API layer
- Migration tracker
- Feature parity matrix
- Technical debt dashboard
- Audit logging
- Role-based access demo
- Local setup
- Production hosting notes
- Vercel frontend note
- Container host backend note
- Screenshots placeholder
- Resume bullet
- Future roadmap

Use this exact resume bullet:

Built a ColdFusion-to-React modernization dashboard using a Dockerized CFML backend, React, TypeScript, PostgreSQL, REST-style APIs, migration tracking, role-based access, audit logging, and side-by-side legacy vs modern workflow comparison.

## Git behavior

Set up Git after the first successful scaffold build.

Repo name:
legacy-modernization-dashboard

Do not overwrite this CLAUDE.md file.
Do not overwrite .claude/settings.json.

## Final QA

Review the project as:
- Senior Full-Stack Engineer
- Legacy Modernization Lead
- ColdFusion Developer
- React Frontend Engineer
- Engineering Manager
- Recruiter
- Accessibility Reviewer

Check:
- ColdFusion backend structure
- React UI quality
- Docker setup
- SQL quality
- migration story clarity
- dashboard usefulness
- README strength
- no exposed secrets
- broken imports
- build errors
- mobile layout
- accessibility

Fix issues found.

## Final response

Summarize:
- What was created
- How to run Docker
- How to run the ColdFusion backend
- How to run the React frontend
- What legacy screens exist
- What modern screens exist
- Where API endpoints live
- Where audit logging lives
- What to demo first
- What should be improved next
