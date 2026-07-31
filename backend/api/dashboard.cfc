/**
 * api/dashboard.cfc
 * GET /api/dashboard - aggregated KPIs for the command center dashboard.
 * Pulls from the SQL views in sql/003_views.sql plus MigrationService, so
 * this endpoint stays a thin composition layer rather than owning logic.
 */
component {

    variables.datasource = "acmeops";

    function handle(required array segments, required string role, required numeric userId, required any sendJson) {
        var ticketSummary = queryExecute("SELECT * FROM v_ticket_summary", {}, { datasource: variables.datasource });
        var slaCompliance = queryExecute("SELECT * FROM v_sla_compliance LIMIT 1", {}, { datasource: variables.datasource });
        var techDebt = queryExecute("SELECT * FROM v_technical_debt_score", {}, { datasource: variables.datasource });
        var featureParity = queryExecute("SELECT * FROM v_feature_parity_summary", {}, { datasource: variables.datasource });

        var migrationService = new services.MigrationService(auditService = application.auditService);
        var migrationProgress = migrationService.getProgressSummary();
        var legacyRisk = migrationService.getLegacyRiskScore();

        var recentAudit = application.auditService.listRecent(limit = 8);

        arguments.sendJson({
            "openTickets": ticketSummary.recordCount ? ticketSummary.open_tickets[1] : 0,
            "breachedTickets": ticketSummary.recordCount ? ticketSummary.breached_tickets[1] : 0,
            "openCriticalTickets": ticketSummary.recordCount ? ticketSummary.open_critical_tickets[1] : 0,
            "totalTickets": ticketSummary.recordCount ? ticketSummary.total_tickets[1] : 0,
            "slaCompliancePct": slaCompliance.recordCount ? slaCompliance.avg_sla_compliance_pct[1] : 100,
            "avgResolutionHours": slaCompliance.recordCount ? slaCompliance.avg_resolution_hours[1] : 0,
            "migrationProgress": migrationProgress,
            "legacyRiskScore": legacyRisk,
            "technicalDebtScore": techDebt.recordCount ? techDebt.technical_debt_score[1] : 0,
            "technicalDebtEffortDays": techDebt.recordCount ? techDebt.total_estimated_effort_days[1] : 0,
            "featureParitySummary": {
                "parity": featureParity.recordCount ? featureParity.parity_count[1] : 0,
                "improved": featureParity.recordCount ? featureParity.improved_count[1] : 0,
                "gap": featureParity.recordCount ? featureParity.gap_count[1] : 0,
                "planned": featureParity.recordCount ? featureParity.planned_count[1] : 0
            },
            "recentAuditEvents": recentAudit
        });
    }

}
