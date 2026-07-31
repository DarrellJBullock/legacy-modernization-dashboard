-- ============================================================================
-- 003_views.sql
-- Dashboard summary views. These back the /api/dashboard and reporting
-- screens so the API layer stays a thin pass-through over pre-aggregated SQL
-- rather than doing aggregation in CFML.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- v_ticket_summary: open/breached counts by status and priority
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_ticket_summary AS
SELECT
    COUNT(*) FILTER (WHERE status NOT IN ('Resolved', 'Closed'))              AS open_tickets,
    COUNT(*) FILTER (WHERE status = 'Resolved')                              AS resolved_tickets,
    COUNT(*) FILTER (WHERE status = 'Closed')                                AS closed_tickets,
    COUNT(*) FILTER (WHERE sla_breached = true)                              AS breached_tickets,
    COUNT(*) FILTER (WHERE priority = 'Critical' AND status NOT IN ('Resolved','Closed')) AS open_critical_tickets,
    COUNT(*)                                                                  AS total_tickets
FROM tickets;

-- ----------------------------------------------------------------------------
-- v_sla_compliance: latest month rollup, portfolio-wide
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_sla_compliance AS
SELECT
    metric_month,
    SUM(tickets_opened)   AS tickets_opened,
    SUM(tickets_resolved) AS tickets_resolved,
    SUM(tickets_breached) AS tickets_breached,
    ROUND(AVG(sla_compliance_pct)::numeric, 2)   AS avg_sla_compliance_pct,
    ROUND(AVG(avg_resolution_hours)::numeric, 2) AS avg_resolution_hours
FROM sla_metrics
GROUP BY metric_month
ORDER BY metric_month DESC;

-- ----------------------------------------------------------------------------
-- v_migration_progress: overall + per-status rollup
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_migration_progress AS
SELECT
    COUNT(*)                                                        AS total_items,
    COUNT(*) FILTER (WHERE status = 'Completed')                    AS completed_items,
    COUNT(*) FILTER (WHERE status = 'Blocked')                      AS blocked_items,
    COUNT(*) FILTER (WHERE status = 'In Progress')                  AS in_progress_items,
    COUNT(*) FILTER (WHERE status = 'Not Started')                  AS not_started_items,
    COUNT(*) FILTER (WHERE status = 'Ready for Review')             AS ready_for_review_items,
    ROUND(AVG(percent_complete)::numeric, 1)                        AS avg_percent_complete,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE status = 'Completed') / NULLIF(COUNT(*), 0),
        1
    ) AS completed_pct
FROM migration_items;

-- ----------------------------------------------------------------------------
-- v_legacy_risk_score: weighted risk score from migration items (0-100,
-- higher = riskier). Used for the "Legacy Risk Score" dashboard card.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_legacy_risk_score AS
SELECT
    ROUND(
        100.0 * (
            COUNT(*) FILTER (WHERE risk_level = 'Critical') * 4 +
            COUNT(*) FILTER (WHERE risk_level = 'High') * 3 +
            COUNT(*) FILTER (WHERE risk_level = 'Medium') * 2 +
            COUNT(*) FILTER (WHERE risk_level = 'Low') * 1
        ) / NULLIF(COUNT(*) * 4, 0),
        1
    ) AS legacy_risk_score,
    COUNT(*) FILTER (WHERE risk_level = 'Critical') AS critical_count,
    COUNT(*) FILTER (WHERE risk_level = 'High')     AS high_count,
    COUNT(*) FILTER (WHERE risk_level = 'Medium')   AS medium_count,
    COUNT(*) FILTER (WHERE risk_level = 'Low')      AS low_count
FROM migration_items
WHERE status <> 'Completed';

-- ----------------------------------------------------------------------------
-- v_technical_debt_score: weighted score from open debt items (0-100)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_technical_debt_score AS
SELECT
    ROUND(
        100.0 * (
            COUNT(*) FILTER (WHERE severity = 'Critical') * 4 +
            COUNT(*) FILTER (WHERE severity = 'High') * 3 +
            COUNT(*) FILTER (WHERE severity = 'Medium') * 2 +
            COUNT(*) FILTER (WHERE severity = 'Low') * 1
        ) / NULLIF(COUNT(*) * 4, 0),
        1
    ) AS technical_debt_score,
    SUM(estimated_effort_days) AS total_estimated_effort_days,
    COUNT(*) AS total_items
FROM technical_debt_items;

-- ----------------------------------------------------------------------------
-- v_recent_audit_events: latest 20 audit events with user/role joined in
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_recent_audit_events AS
SELECT
    ae.id,
    ae.event_type,
    ae.user_id,
    u.full_name  AS user_name,
    r.name       AS role_name,
    ae.resource_type,
    ae.resource_id,
    ae.status,
    ae.detail,
    ae.created_at
FROM audit_events ae
LEFT JOIN users u ON u.id = ae.user_id
LEFT JOIN roles r ON r.id = u.role_id
ORDER BY ae.created_at DESC
LIMIT 20;

-- ----------------------------------------------------------------------------
-- v_feature_parity_summary: counts by parity_status
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_feature_parity_summary AS
SELECT
    COUNT(*) FILTER (WHERE parity_status = 'Parity')   AS parity_count,
    COUNT(*) FILTER (WHERE parity_status = 'Improved')  AS improved_count,
    COUNT(*) FILTER (WHERE parity_status = 'Gap')       AS gap_count,
    COUNT(*) FILTER (WHERE parity_status = 'Planned')   AS planned_count,
    COUNT(*)                                            AS total_count
FROM feature_parity_items;
