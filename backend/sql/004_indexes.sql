-- ============================================================================
-- 004_indexes.sql
-- Indexes for the query patterns used by the API layer: ticket list
-- filtering, comment/approval lookups by ticket, and audit log browsing.
-- ============================================================================

CREATE INDEX idx_tickets_status            ON tickets (status);
CREATE INDEX idx_tickets_priority          ON tickets (priority);
CREATE INDEX idx_tickets_department_id     ON tickets (department_id);
CREATE INDEX idx_tickets_assigned_to_id    ON tickets (assigned_to_id);
CREATE INDEX idx_tickets_created_at        ON tickets (created_at DESC);
CREATE INDEX idx_tickets_sla_breached      ON tickets (sla_breached) WHERE sla_breached = true;

CREATE INDEX idx_ticket_comments_ticket_id ON ticket_comments (ticket_id);

CREATE INDEX idx_approvals_ticket_id       ON approvals (ticket_id);
CREATE INDEX idx_approvals_decision        ON approvals (decision);

CREATE INDEX idx_audit_events_created_at   ON audit_events (created_at DESC);
CREATE INDEX idx_audit_events_event_type   ON audit_events (event_type);
CREATE INDEX idx_audit_events_user_id      ON audit_events (user_id);

CREATE INDEX idx_migration_items_status    ON migration_items (status);
CREATE INDEX idx_migration_items_risk      ON migration_items (risk_level);

CREATE INDEX idx_users_role_id             ON users (role_id);
CREATE INDEX idx_users_department_id       ON users (department_id);

CREATE INDEX idx_sla_metrics_month         ON sla_metrics (metric_month DESC);
