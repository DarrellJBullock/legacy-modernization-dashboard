/**
 * services/ExportService.cfc
 * Generates CSV exports for tickets and migration items. This replaces the
 * legacy reports.cfm export logic (see technical debt item "Tight coupling
 * between reports.cfm and CSV") with a format-agnostic, audit-logged path.
 */
component accessors="true" {

    variables.datasource = "acmeops";
    variables.auditService = "";
    variables.validExportTypes = ["tickets", "migration", "audit"];

    function init(required services.AuditService auditService) {
        variables.auditService = arguments.auditService;
        return this;
    }

    struct function createExport(required string exportType, numeric actingUserId = 0) {
        if (!arrayFindNoCase(variables.validExportTypes, arguments.exportType)) {
            throw(type = "InvalidExportType", message = "'#arguments.exportType#' is not a supported export type.");
        }

        var csv = "";
        switch (arguments.exportType) {
            case "tickets":
                csv = buildTicketsCsv();
                break;
            case "migration":
                csv = buildMigrationCsv();
                break;
            case "audit":
                csv = buildAuditCsv();
                break;
        }

        variables.auditService.log(
            eventType = "EXPORT_CREATED",
            userId = arguments.actingUserId,
            resourceType = "export",
            resourceId = arguments.exportType,
            detail = "Generated CSV export for '#arguments.exportType#'."
        );

        return {
            "exportType": arguments.exportType,
            "generatedAt": dateTimeFormat(now(), "iso"),
            "rowCount": listLen(csv, chr(10)) - 1,
            "csv": csv
        };
    }

    private string function buildTicketsCsv() {
        var qry = queryExecute(
            "SELECT ticket_number, subject, status, priority, sla_breached, created_at FROM tickets ORDER BY created_at DESC",
            {}, { datasource: variables.datasource }
        );
        var lines = ["ticket_number,subject,status,priority,sla_breached,created_at"];
        for (var row in qry) {
            arrayAppend(lines, '#row.ticket_number#,"#replace(row.subject, '"', "'", "all")#",#row.status#,#row.priority#,#row.sla_breached#,#dateTimeFormat(row.created_at, "iso")#');
        }
        return arrayToList(lines, chr(10));
    }

    private string function buildMigrationCsv() {
        var qry = queryExecute(
            "SELECT screen_name, status, risk_level, owner_name, percent_complete FROM migration_items ORDER BY screen_name",
            {}, { datasource: variables.datasource }
        );
        var lines = ["screen_name,status,risk_level,owner_name,percent_complete"];
        for (var row in qry) {
            arrayAppend(lines, '"#row.screen_name#",#row.status#,#row.risk_level#,"#row.owner_name#",#row.percent_complete#');
        }
        return arrayToList(lines, chr(10));
    }

    private string function buildAuditCsv() {
        var qry = queryExecute(
            "SELECT event_type, resource_type, resource_id, status, created_at FROM audit_events ORDER BY created_at DESC LIMIT 200",
            {}, { datasource: variables.datasource }
        );
        var lines = ["event_type,resource_type,resource_id,status,created_at"];
        for (var row in qry) {
            arrayAppend(lines, '#row.event_type#,#row.resource_type#,#row.resource_id#,#row.status#,#dateTimeFormat(row.created_at, "iso")#');
        }
        return arrayToList(lines, chr(10));
    }

}
