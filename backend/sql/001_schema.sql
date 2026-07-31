-- ============================================================================
-- 001_schema.sql
-- AcmeOps Legacy Modernization Dashboard - core schema
-- Synthetic internal-operations data model. No real company or user data.
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- ----------------------------------------------------------------------------
-- roles
-- ----------------------------------------------------------------------------
CREATE TABLE roles (
    id              SERIAL PRIMARY KEY,
    name            VARCHAR(64) NOT NULL UNIQUE,
    description     TEXT NOT NULL DEFAULT '',
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ----------------------------------------------------------------------------
-- departments
-- ----------------------------------------------------------------------------
CREATE TABLE departments (
    id              SERIAL PRIMARY KEY,
    name            VARCHAR(120) NOT NULL UNIQUE,
    description     TEXT NOT NULL DEFAULT '',
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ----------------------------------------------------------------------------
-- users (synthetic demo identities only - no credentials stored)
-- ----------------------------------------------------------------------------
CREATE TABLE users (
    id              SERIAL PRIMARY KEY,
    full_name       VARCHAR(120) NOT NULL,
    email           VARCHAR(160) NOT NULL UNIQUE,
    role_id         INTEGER NOT NULL REFERENCES roles(id),
    department_id   INTEGER REFERENCES departments(id),
    is_active       BOOLEAN NOT NULL DEFAULT true,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ----------------------------------------------------------------------------
-- tickets
-- ----------------------------------------------------------------------------
CREATE TABLE tickets (
    id                  SERIAL PRIMARY KEY,
    ticket_number       VARCHAR(20) NOT NULL UNIQUE,
    subject             VARCHAR(200) NOT NULL,
    description         TEXT NOT NULL DEFAULT '',
    status              VARCHAR(30) NOT NULL DEFAULT 'New'
                        CHECK (status IN ('New','Open','In Review','Waiting on Approval','Resolved','Closed')),
    priority            VARCHAR(20) NOT NULL DEFAULT 'Medium'
                        CHECK (priority IN ('Low','Medium','High','Critical')),
    department_id       INTEGER REFERENCES departments(id),
    requested_by_id     INTEGER REFERENCES users(id),
    assigned_to_id      INTEGER REFERENCES users(id),
    sla_due_at          TIMESTAMPTZ,
    sla_breached        BOOLEAN NOT NULL DEFAULT false,
    legacy_source_screen VARCHAR(120) NOT NULL DEFAULT 'legacy/tickets.cfm',
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ----------------------------------------------------------------------------
-- ticket_comments
-- ----------------------------------------------------------------------------
CREATE TABLE ticket_comments (
    id              SERIAL PRIMARY KEY,
    ticket_id       INTEGER NOT NULL REFERENCES tickets(id) ON DELETE CASCADE,
    author_id       INTEGER REFERENCES users(id),
    body            TEXT NOT NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ----------------------------------------------------------------------------
-- approvals
-- ----------------------------------------------------------------------------
CREATE TABLE approvals (
    id                  SERIAL PRIMARY KEY,
    ticket_id           INTEGER NOT NULL REFERENCES tickets(id) ON DELETE CASCADE,
    requested_by_id     INTEGER REFERENCES users(id),
    approver_id         INTEGER REFERENCES users(id),
    decision            VARCHAR(20) NOT NULL DEFAULT 'Pending'
                        CHECK (decision IN ('Pending','Approved','Rejected')),
    decision_notes      TEXT NOT NULL DEFAULT '',
    decided_at          TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ----------------------------------------------------------------------------
-- audit_events
-- ----------------------------------------------------------------------------
CREATE TABLE audit_events (
    id              SERIAL PRIMARY KEY,
    event_type      VARCHAR(60) NOT NULL
                    CHECK (event_type IN (
                        'TICKET_VIEWED','TICKET_UPDATED','APPROVAL_CHANGED','ROLE_CHANGED',
                        'LEGACY_PAGE_VIEWED','MODERN_PAGE_VIEWED','API_ENDPOINT_CALLED',
                        'EXPORT_CREATED','ACCESS_DENIED','MIGRATION_STATUS_CHANGED'
                    )),
    user_id         INTEGER REFERENCES users(id),
    resource_type   VARCHAR(60) NOT NULL DEFAULT '',
    resource_id     VARCHAR(60) NOT NULL DEFAULT '',
    status          VARCHAR(20) NOT NULL DEFAULT 'SUCCESS' CHECK (status IN ('SUCCESS','FAILURE')),
    detail          TEXT NOT NULL DEFAULT '',
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ----------------------------------------------------------------------------
-- migration_items
-- ----------------------------------------------------------------------------
CREATE TABLE migration_items (
    id                  SERIAL PRIMARY KEY,
    screen_name         VARCHAR(120) NOT NULL,
    legacy_path         VARCHAR(160) NOT NULL,
    modern_route         VARCHAR(160) NOT NULL,
    status              VARCHAR(30) NOT NULL DEFAULT 'Not Started'
                        CHECK (status IN ('Not Started','In Progress','Blocked','Ready for Review','Completed')),
    risk_level          VARCHAR(20) NOT NULL DEFAULT 'Medium'
                        CHECK (risk_level IN ('Low','Medium','High','Critical')),
    owner_name          VARCHAR(120) NOT NULL DEFAULT '',
    target_date         DATE,
    percent_complete    INTEGER NOT NULL DEFAULT 0 CHECK (percent_complete BETWEEN 0 AND 100),
    notes               TEXT NOT NULL DEFAULT '',
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ----------------------------------------------------------------------------
-- feature_parity_items
-- ----------------------------------------------------------------------------
CREATE TABLE feature_parity_items (
    id                  SERIAL PRIMARY KEY,
    feature_name        VARCHAR(160) NOT NULL,
    legacy_screen        VARCHAR(160) NOT NULL,
    modern_screen        VARCHAR(160) NOT NULL,
    legacy_supported     BOOLEAN NOT NULL DEFAULT true,
    modern_supported     BOOLEAN NOT NULL DEFAULT false,
    parity_status        VARCHAR(30) NOT NULL DEFAULT 'Gap'
                        CHECK (parity_status IN ('Parity','Improved','Gap','Planned')),
    notes               TEXT NOT NULL DEFAULT ''
);

-- ----------------------------------------------------------------------------
-- technical_debt_items
-- ----------------------------------------------------------------------------
CREATE TABLE technical_debt_items (
    id                  SERIAL PRIMARY KEY,
    title               VARCHAR(160) NOT NULL,
    area                VARCHAR(120) NOT NULL,
    severity            VARCHAR(20) NOT NULL DEFAULT 'Medium'
                        CHECK (severity IN ('Low','Medium','High','Critical')),
    business_impact      TEXT NOT NULL DEFAULT '',
    recommendation       TEXT NOT NULL DEFAULT '',
    estimated_effort_days NUMERIC(5,1) NOT NULL DEFAULT 1,
    refactor_priority     INTEGER NOT NULL DEFAULT 3,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ----------------------------------------------------------------------------
-- api_endpoints
-- ----------------------------------------------------------------------------
CREATE TABLE api_endpoints (
    id                  SERIAL PRIMARY KEY,
    method              VARCHAR(10) NOT NULL,
    path                VARCHAR(160) NOT NULL,
    description         TEXT NOT NULL DEFAULT '',
    legacy_source        VARCHAR(160) NOT NULL DEFAULT '',
    modern_replacement    VARCHAR(160) NOT NULL DEFAULT '',
    sample_response     JSONB
);

-- ----------------------------------------------------------------------------
-- sla_metrics (monthly rollups)
-- ----------------------------------------------------------------------------
CREATE TABLE sla_metrics (
    id                  SERIAL PRIMARY KEY,
    metric_month        DATE NOT NULL,
    department_id       INTEGER REFERENCES departments(id),
    tickets_opened      INTEGER NOT NULL DEFAULT 0,
    tickets_resolved    INTEGER NOT NULL DEFAULT 0,
    tickets_breached    INTEGER NOT NULL DEFAULT 0,
    sla_compliance_pct  NUMERIC(5,2) NOT NULL DEFAULT 100,
    avg_resolution_hours NUMERIC(6,2) NOT NULL DEFAULT 0,
    UNIQUE (metric_month, department_id)
);
