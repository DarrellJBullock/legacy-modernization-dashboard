<!---
    legacy/reports.cfm
    Legacy CFML screen, preserved for modernization comparison.
    Static SLA + technical debt report with a CSV export tightly coupled to
    this template (see technical_debt_items: "Tight coupling between
    reports.cfm and CSV"). See the React /tech-debt and / (dashboard)
    routes for the modernized replacement.
--->
<cfscript>
    datasource = "acmeops";

    if (structKeyExists(url, "export") and url.export eq "1") {
        result = application.exportService.createExport(exportType = "tickets", actingUserId = session.currentUserId);
        cfheader(name = "Content-Disposition", value = "attachment; filename=acmeops_tickets_export.csv");
        cfcontent(type = "text/csv");
        writeOutput(result.csv);
        abort;
    }

    slaQry = queryExecute("SELECT * FROM v_sla_compliance", {}, { datasource: datasource });
    debtQry = queryExecute("SELECT * FROM technical_debt_items ORDER BY refactor_priority", {}, { datasource: datasource });

    application.auditService.log(
        eventType = "LEGACY_PAGE_VIEWED",
        userId = session.currentUserId,
        resourceType = "legacy_page",
        resourceId = "legacy/reports.cfm"
    );
</cfscript>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>AcmeOps :: Reports (Legacy)</title>
    <style>
        body { font-family: Tahoma, Geneva, sans-serif; background:#d9d9d9; color:#111; margin:0; }
        .banner { background:#7a1f1f; color:#fff; padding:6px 12px; font-size:12px; font-weight:bold; }
        .titlebar { background:#003366; color:#fff; padding:10px 16px; font-size:18px; }
        .content { padding:16px; }
        .panel { background:#fff; border:1px solid #999; padding:12px; margin-bottom:14px; }
        table { border-collapse: collapse; width:100%; }
        th, td { border:1px solid #999; padding:4px 8px; font-size:12px; text-align:left; }
        th { background:#c0c0c0; }
        tr:nth-child(even) { background:#f0f0f0; }
        .sev-Critical { color:#7a1f1f; font-weight:bold; }
        .sev-High { color:#a15c00; font-weight:bold; }
    </style>
</head>
<body>
    <div class="banner">Legacy CFML screen, preserved for modernization comparison.</div>
    <div class="titlebar">AcmeOps Internal Systems &raquo; Reports</div>
    <div class="content">
        <div class="panel">
            <strong>Monthly SLA Compliance</strong>
            <table>
                <tr><th>Month</th><th>Opened</th><th>Resolved</th><th>Breached</th><th>Compliance %</th><th>Avg Resolution (hrs)</th></tr>
                <cfoutput>
                <cfloop query="slaQry">
                    <tr>
                        <td>#dateFormat(metric_month, "mmm yyyy")#</td>
                        <td>#tickets_opened#</td>
                        <td>#tickets_resolved#</td>
                        <td>#tickets_breached#</td>
                        <td>#avg_sla_compliance_pct#%</td>
                        <td>#avg_resolution_hours#</td>
                    </tr>
                </cfloop>
                </cfoutput>
            </table>
        </div>

        <div class="panel">
            <strong>Technical Debt Register</strong>
            <table>
                <tr><th>Title</th><th>Area</th><th>Severity</th><th>Est. Effort (days)</th><th>Priority</th></tr>
                <cfoutput>
                <cfloop query="debtQry">
                    <tr>
                        <td>#htmlEditFormat(title)#</td>
                        <td>#area#</td>
                        <td class="sev-#severity#">#severity#</td>
                        <td>#estimated_effort_days#</td>
                        <td>#refactor_priority#</td>
                    </tr>
                </cfloop>
                </cfoutput>
            </table>
        </div>

        <p><a href="reports.cfm?export=1">Export Tickets to CSV</a> (legacy export path, logs EXPORT_CREATED)</p>
    </div>
</body>
</html>
