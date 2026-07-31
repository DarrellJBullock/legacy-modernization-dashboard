-- ============================================================================
-- 002_seed.sql
-- Synthetic seed data for AcmeOps. All names, emails, and records are
-- fictional and generated for portfolio/demo purposes only.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- roles (7)
-- ----------------------------------------------------------------------------
INSERT INTO roles (name, description) VALUES
    ('Admin', 'Full access to every module, including audit and role management.'),
    ('Engineering Manager', 'Dashboards, risks, migration status, and reporting.'),
    ('Legacy Maintainer', 'Legacy CFML screens and backend workflow detail.'),
    ('Modernization Lead', 'Migration tracker, feature parity, risks, and roadmap.'),
    ('Support Agent', 'Ticket queue and approval workflow.'),
    ('Auditor', 'Audit logs and access history only.'),
    ('Read Only', 'Summary dashboards only, no write access.');

-- ----------------------------------------------------------------------------
-- departments (5)
-- ----------------------------------------------------------------------------
INSERT INTO departments (name, description) VALUES
    ('IT Operations', 'Internal infrastructure, tooling, and service desk.'),
    ('Engineering', 'Product engineering and platform modernization.'),
    ('Finance', 'Internal finance operations and vendor requests.'),
    ('Human Resources', 'Employee lifecycle and internal HR requests.'),
    ('Customer Support', 'Front-line ticket triage for internal customers.');

-- ----------------------------------------------------------------------------
-- users (6) - synthetic demo identities, one per primary role focus
-- ----------------------------------------------------------------------------
INSERT INTO users (full_name, email, role_id, department_id, is_active) VALUES
    ('Dana Whitfield',  'dana.whitfield@acmeops.demo',  (SELECT id FROM roles WHERE name='Admin'),                1, true),
    ('Marcus Ellery',   'marcus.ellery@acmeops.demo',   (SELECT id FROM roles WHERE name='Engineering Manager'),  2, true),
    ('Priya Natarajan', 'priya.natarajan@acmeops.demo', (SELECT id FROM roles WHERE name='Legacy Maintainer'),    2, true),
    ('Sofia Reyes',     'sofia.reyes@acmeops.demo',     (SELECT id FROM roles WHERE name='Modernization Lead'),   2, true),
    ('Jordan Lake',     'jordan.lake@acmeops.demo',     (SELECT id FROM roles WHERE name='Support Agent'),        5, true),
    ('Ines Kowalski',   'ines.kowalski@acmeops.demo',   (SELECT id FROM roles WHERE name='Auditor'),              3, true);

-- ----------------------------------------------------------------------------
-- tickets (50) - generated deterministically for a realistic, varied queue
-- ----------------------------------------------------------------------------
INSERT INTO tickets (
    ticket_number, subject, description, status, priority,
    department_id, requested_by_id, assigned_to_id,
    sla_due_at, sla_breached, legacy_source_screen, created_at, updated_at
)
SELECT
    'ACM-' || LPAD(n::text, 4, '0'),
    subjects[1 + (n % array_length(subjects, 1))],
    'Synthetic internal request generated for demo purposes. Reference #' || n || '.',
    statuses[1 + (n % array_length(statuses, 1))],
    priorities[1 + (n % array_length(priorities, 1))],
    1 + (n % 5),
    1 + (n % 6),
    1 + ((n + 2) % 6),
    now() - (n || ' hours')::interval + interval '48 hours',
    (n % 7 = 0),
    'legacy/tickets.cfm',
    now() - ((60 - n) || ' hours')::interval,
    now() - ((60 - n) || ' hours')::interval + ((n % 5) || ' hours')::interval
FROM generate_series(1, 50) AS n,
LATERAL (
    SELECT ARRAY[
        'VPN access request', 'Password reset for legacy admin console', 'New laptop provisioning',
        'Approval needed for vendor invoice', 'Expense report discrepancy', 'Onboarding checklist for new hire',
        'Report export failing on reports.cfm', 'Ticket queue running slow', 'Access request for finance dashboard',
        'Legacy users.cfm showing stale data', 'SLA breach investigation', 'Migration blocker on approvals workflow'
    ] AS subjects
) s,
LATERAL (
    SELECT ARRAY['New','Open','In Review','Waiting on Approval','Resolved','Closed'] AS statuses
) st,
LATERAL (
    SELECT ARRAY['Low','Medium','High','Critical'] AS priorities
) p;

-- ----------------------------------------------------------------------------
-- ticket_comments (25)
-- ----------------------------------------------------------------------------
INSERT INTO ticket_comments (ticket_id, author_id, body, created_at)
SELECT
    1 + (n % 50),
    1 + ((n + 1) % 6),
    CASE (n % 4)
        WHEN 0 THEN 'Looked into this - reproduced on the legacy screen, escalating to modernization lead.'
        WHEN 1 THEN 'Approved pending finance sign-off, see approvals workflow for status.'
        WHEN 2 THEN 'Updated ticket status after confirming with requester over email.'
        ELSE 'This is a good candidate to track on the migration tracker as a parity gap.'
    END,
    now() - ((50 - n) || ' hours')::interval
FROM generate_series(1, 25) AS n;

-- ----------------------------------------------------------------------------
-- approvals (15)
-- ----------------------------------------------------------------------------
INSERT INTO approvals (ticket_id, requested_by_id, approver_id, decision, decision_notes, decided_at, created_at)
SELECT
    1 + (n % 50),
    1 + (n % 6),
    1 + ((n + 3) % 6),
    CASE (n % 3) WHEN 0 THEN 'Pending' WHEN 1 THEN 'Approved' ELSE 'Rejected' END,
    CASE (n % 3)
        WHEN 0 THEN ''
        WHEN 1 THEN 'Approved - within budget and policy.'
        ELSE 'Rejected - needs additional department head sign-off.'
    END,
    CASE WHEN (n % 3) = 0 THEN NULL ELSE now() - (n || ' hours')::interval END,
    now() - ((n + 10) || ' hours')::interval
FROM generate_series(1, 15) AS n;

-- ----------------------------------------------------------------------------
-- audit_events (30)
-- ----------------------------------------------------------------------------
INSERT INTO audit_events (event_type, user_id, resource_type, resource_id, status, detail, created_at)
SELECT
    (ARRAY[
        'TICKET_VIEWED','TICKET_UPDATED','APPROVAL_CHANGED','ROLE_CHANGED','LEGACY_PAGE_VIEWED',
        'MODERN_PAGE_VIEWED','API_ENDPOINT_CALLED','EXPORT_CREATED','ACCESS_DENIED','MIGRATION_STATUS_CHANGED'
    ])[1 + (n % 10)],
    1 + (n % 6),
    (ARRAY['ticket','approval','user','migration_item','export'])[1 + (n % 5)],
    (1 + (n % 50))::text,
    CASE WHEN (n % 9 = 0) THEN 'FAILURE' ELSE 'SUCCESS' END,
    'Synthetic audit event #' || n || ' generated for demo purposes.',
    now() - ((30 - n) || ' hours')::interval
FROM generate_series(1, 30) AS n;

-- ----------------------------------------------------------------------------
-- migration_items (20)
-- ----------------------------------------------------------------------------
INSERT INTO migration_items (screen_name, legacy_path, modern_route, status, risk_level, owner_name, target_date, percent_complete, notes, updated_at) VALUES
    ('Ticket Queue',            'legacy/tickets.cfm',       '/tickets',          'Completed',         'Low',      'Sofia Reyes',     '2026-02-01', 100, 'Fully migrated with search, filters, and SLA badges.', now()),
    ('Ticket Detail',           'legacy/ticketDetail.cfm',  '/tickets/:id',      'Completed',         'Low',      'Sofia Reyes',     '2026-02-01', 100, 'Includes comments, approval state, audit history.', now()),
    ('Approvals Workflow',      'legacy/approvals.cfm',     '/approvals',        'Ready for Review',  'Medium',   'Sofia Reyes',     '2026-08-15', 85,  'Decision UX in review with support agents.', now()),
    ('User Directory',          'legacy/users.cfm',         '/users',            'In Progress',       'Medium',   'Priya Natarajan', '2026-09-01', 60,  'Role badges done, access summary in progress.', now()),
    ('Reports',                 'legacy/reports.cfm',       '/tech-debt',        'In Progress',       'High',     'Priya Natarajan', '2026-09-30', 40,  'Legacy export logic being extracted into ExportService.', now()),
    ('SLA Dashboard',           'legacy/reports.cfm',       '/',                 'In Progress',       'Medium',   'Marcus Ellery',   '2026-08-20', 55,  'KPI cards live, drilldowns pending.', now()),
    ('Audit Trail',             'n/a (new capability)',     '/audit-log',        'Completed',         'Low',      'Ines Kowalski',   '2026-01-15', 100, 'New capability, legacy had no structured audit log.', now()),
    ('Migration Tracker',       'n/a (new capability)',     '/migration',        'Completed',         'Low',      'Sofia Reyes',     '2026-01-20', 100, 'Meta: this tracker itself, seeded as a completed item.', now()),
    ('Feature Parity Matrix',   'n/a (new capability)',     '/legacy-compare',   'Completed',         'Low',      'Sofia Reyes',     '2026-01-25', 100, 'New capability for stakeholder visibility.', now()),
    ('API Explorer',            'n/a (new capability)',     '/api-explorer',     'Ready for Review',  'Low',      'Marcus Ellery',   '2026-08-05', 90,  'Sample response previews being finalized.', now()),
    ('Role-Based Access',       'legacy/users.cfm',         'app-wide',          'In Progress',       'High',     'Priya Natarajan', '2026-10-01', 45,  'Legacy screens have no granular RBAC, high migration risk.', now()),
    ('Vendor Invoice Approval', 'legacy/approvals.cfm',     '/approvals',        'Blocked',           'High',     'Jordan Lake',     '2026-09-10', 20,  'Blocked on finance sign-off for new decision audit fields.', now()),
    ('Department Requests',     'legacy/tickets.cfm',       '/tickets',          'Not Started',       'Medium',   'Jordan Lake',     '2026-11-01', 0,   'Scoped but not started; depends on ticket_type field.', now()),
    ('HR Onboarding Workflow',  'legacy/tickets.cfm',       '/tickets',          'Not Started',       'Critical', 'Marcus Ellery',   '2026-11-15', 0,   'High business impact, no owner assigned yet.', now()),
    ('Legacy Export Jobs',      'legacy/reports.cfm',       '/api-explorer',     'Blocked',           'Critical', 'Priya Natarajan', '2026-09-20', 15,  'CSV export logic tightly coupled to legacy report templates.', now()),
    ('SLA Metrics Pipeline',    'legacy/reports.cfm',       '/',                 'In Progress',       'Medium',   'Marcus Ellery',   '2026-08-25', 50,  'Monthly rollups migrated, real-time metrics pending.', now()),
    ('User Session Handling',   'Application.cfc',          'app-wide (auth)',   'Not Started',       'Critical', 'Dana Whitfield',  '2026-12-01', 5,   'Legacy session-based auth needs token-based replacement.', now()),
    ('Approval Notifications',  'n/a (new capability)',     '/approvals',        'Not Started',       'Low',      'Jordan Lake',     '2026-12-15', 0,   'Email notifications not yet scoped for React app.', now()),
    ('Technical Debt Register', 'n/a (new capability)',     '/tech-debt',        'Completed',         'Low',      'Priya Natarajan', '2026-02-10', 100, 'New capability replacing tribal knowledge spreadsheet.', now()),
    ('Legacy Reports Archive',  'legacy/reports.cfm',       '/tech-debt',        'Blocked',           'Medium',   'Priya Natarajan', '2026-10-15', 25,  'Historical report formats need reconciliation before cutover.', now());

-- ----------------------------------------------------------------------------
-- feature_parity_items (20)
-- ----------------------------------------------------------------------------
INSERT INTO feature_parity_items (feature_name, legacy_screen, modern_screen, legacy_supported, modern_supported, parity_status, notes) VALUES
    ('View ticket queue',            'legacy/tickets.cfm',      '/tickets',        true,  true,  'Parity',   'Same data, modern table with sorting.'),
    ('Search tickets',               'legacy/tickets.cfm',      '/tickets',        false, true,  'Improved', 'Legacy required a full page postback per search.'),
    ('Filter by status/priority',    'legacy/tickets.cfm',      '/tickets',        false, true,  'Improved', 'New client-side filters with SLA risk badges.'),
    ('View ticket detail',           'legacy/ticketDetail.cfm', '/tickets/:id',    true,  true,  'Parity',   'Same fields, modern layout.'),
    ('Ticket comment thread',        'legacy/ticketDetail.cfm', '/tickets/:id',    true,  true,  'Parity',   'Comments now render with author + timestamp inline.'),
    ('Update ticket status',         'legacy/ticketDetail.cfm', '/tickets/:id',    true,  true,  'Improved', 'Now audit-logged via TICKET_UPDATED.'),
    ('Approve/reject request',       'legacy/approvals.cfm',    '/approvals',      true,  true,  'Parity',   'Decision workflow preserved.'),
    ('Approval audit trail',         'legacy/approvals.cfm',    '/approvals',      false, true,  'Improved', 'Legacy had no structured history of decisions.'),
    ('View users',                   'legacy/users.cfm',        '/users',          true,  true,  'Parity',   'Directory view preserved.'),
    ('Role badges on users',         'legacy/users.cfm',        '/users',          false, true,  'Improved', 'Legacy showed a raw role_id column.'),
    ('Access summary per user',      'legacy/users.cfm',        '/users',          false, false, 'Planned',  'Scoped for a future release, tracked as migration item.'),
    ('Export tickets to CSV',        'legacy/reports.cfm',      '/api-explorer',   true,  false, 'Gap',      'Legacy export still authoritative until ExportService ships.'),
    ('SLA compliance report',        'legacy/reports.cfm',      '/',               true,  true,  'Improved', 'Now a live KPI card instead of a static report.'),
    ('Dashboard KPI summary',        'n/a',                     '/',               false, true,  'Improved', 'New capability, no legacy equivalent.'),
    ('Migration status tracking',    'n/a',                     '/migration',      false, true,  'Improved', 'New capability, no legacy equivalent.'),
    ('Technical debt register',      'n/a',                     '/tech-debt',      false, true,  'Improved', 'New capability, no legacy equivalent.'),
    ('Audit log viewer',             'n/a',                     '/audit-log',      false, true,  'Improved', 'New capability, no legacy equivalent.'),
    ('API documentation/explorer',   'n/a',                     '/api-explorer',   false, true,  'Improved', 'New capability, no legacy equivalent.'),
    ('Role-based view restriction',  'legacy/users.cfm',        'app-wide',        false, true,  'Improved', 'Legacy pages had no role gating at all.'),
    ('Mobile-responsive layout',     'legacy/tickets.cfm',      'app-wide',        false, true,  'Improved', 'Legacy tables are unusable on mobile viewports.');

-- ----------------------------------------------------------------------------
-- technical_debt_items (12)
-- ----------------------------------------------------------------------------
INSERT INTO technical_debt_items (title, area, severity, business_impact, recommendation, estimated_effort_days, refactor_priority) VALUES
    ('No API boundary for legacy screens',          'Architecture',      'Critical', 'Blocks any frontend modernization without full rewrites.',        'Extract REST-style CFC endpoints per domain, as done in api/.', 8, 1),
    ('Session-based auth only',                     'Security',          'Critical', 'No token-based auth path for external clients or mobile.',        'Introduce JWT/OAuth-compatible auth layer alongside session auth.', 6, 1),
    ('Business logic embedded in .cfm templates',   'Maintainability',   'High',     'Bug fixes require editing presentation and logic together.',      'Continue extracting logic into services/*.cfc per TicketService pattern.', 5, 2),
    ('No structured audit logging historically',    'Compliance',        'High',     'Cannot answer "who changed what, when" for legacy actions.',      'AuditService now logs all sensitive actions; backfill is not possible.', 3, 2),
    ('Hand-rolled SQL string concatenation',         'Security',          'Critical', 'Risk of SQL injection in older legacy report queries.',           'Migrate all queries to parameterized queryExecute() calls.', 4, 1),
    ('No automated test coverage on legacy pages',  'Quality',           'High',     'Regressions during modernization are hard to catch early.',       'Add TestBox coverage for services before further extraction.', 5, 2),
    ('Inconsistent status/priority strings',        'Data Quality',      'Medium',   'Reporting logic has to normalize free-text values.',              'Enforce CHECK constraints (done in 001_schema.sql) and dropdowns.', 2, 3),
    ('No pagination on legacy list screens',        'Performance',       'Medium',   'Full table scans render slowly as ticket volume grows.',          'Modern /tickets route paginates and filters server-side.', 3, 3),
    ('Tight coupling between reports.cfm and CSV',  'Maintainability',   'Medium',   'Any report format change requires editing the display template.', 'Move export logic to ExportService with format-agnostic output.', 3, 3),
    ('No role-based UI gating in legacy app',       'Security',          'High',     'Any authenticated session can reach any legacy screen.',           'RoleService now enforces per-route checks in the React app.', 4, 2),
    ('Manual environment configuration',            'DevOps',            'Medium',   'Local setup for legacy app was undocumented and error-prone.',    'Docker Compose + .env.example now standardize local setup.', 2, 4),
    ('No API documentation for internal consumers', 'Developer Experience','Low',    'New engineers had to read CFML source to find endpoints.',        'API Explorer route now documents every endpoint with samples.', 2, 4);

-- ----------------------------------------------------------------------------
-- api_endpoints (12)
-- ----------------------------------------------------------------------------
INSERT INTO api_endpoints (method, path, description, legacy_source, modern_replacement, sample_response) VALUES
    ('GET',  '/api/health',                     'Service health check for uptime monitoring.',                 'n/a',                       'health.cfc',       '{"status":"ok","service":"acmeops-api"}'),
    ('GET',  '/api/dashboard',                   'Aggregated KPIs for the command center dashboard.',           'legacy/reports.cfm',       'dashboard.cfc',    '{"openTickets":18,"slaCompliancePct":92.5}'),
    ('GET',  '/api/tickets',                     'List tickets with optional status/priority filters.',         'legacy/tickets.cfm',       'tickets.cfc',      '{"tickets":[{"id":1,"ticketNumber":"ACM-0001"}]}'),
    ('GET',  '/api/tickets/{id}',                 'Get a single ticket with comments and approval state.',       'legacy/ticketDetail.cfm',  'tickets.cfc',      '{"id":1,"subject":"VPN access request"}'),
    ('POST', '/api/tickets/{id}/status',          'Update a ticket''s status (audit-logged).',                   'legacy/ticketDetail.cfm',  'tickets.cfc',      '{"id":1,"status":"Resolved"}'),
    ('GET',  '/api/approvals',                    'List approval requests with decision state.',                 'legacy/approvals.cfm',     'approvals.cfc',    '{"approvals":[{"id":1,"decision":"Pending"}]}'),
    ('POST', '/api/approvals/{id}/decision',      'Approve or reject a pending approval (audit-logged).',        'legacy/approvals.cfm',     'approvals.cfc',    '{"id":1,"decision":"Approved"}'),
    ('GET',  '/api/users',                        'List synthetic users with role and department.',              'legacy/users.cfm',         'users.cfc',        '{"users":[{"id":1,"fullName":"Dana Whitfield"}]}'),
    ('GET',  '/api/migration',                    'List migration tracker items.',                               'n/a (new capability)',     'migration.cfc',    '{"items":[{"id":1,"status":"Completed"}]}'),
    ('POST', '/api/migration/{id}/status',        'Update a migration item''s status (audit-logged).',           'n/a (new capability)',     'migration.cfc',    '{"id":1,"status":"In Progress"}'),
    ('GET',  '/api/feature-parity',                'List feature parity comparison items.',                       'n/a (new capability)',     'featureParity.cfc','{"items":[{"id":1,"parityStatus":"Parity"}]}'),
    ('GET',  '/api/technical-debt',                'List technical debt register items.',                        'n/a (new capability)',     'technicalDebt.cfc','{"items":[{"id":1,"severity":"Critical"}]}');

-- ----------------------------------------------------------------------------
-- sla_metrics (monthly, per department, 4 months x 5 departments = 20 rows)
-- ----------------------------------------------------------------------------
INSERT INTO sla_metrics (metric_month, department_id, tickets_opened, tickets_resolved, tickets_breached, sla_compliance_pct, avg_resolution_hours)
SELECT
    (date_trunc('month', now()) - (m || ' months')::interval)::date,
    d.id,
    10 + (m * 2) + d.id,
    8 + (m * 2) + d.id,
    (m + d.id) % 3,
    ROUND((100 - ((m + d.id) % 3) * 3.5)::numeric, 2),
    ROUND((6 + ((m + d.id) % 5))::numeric, 2)
FROM generate_series(0, 3) AS m
CROSS JOIN departments d;
