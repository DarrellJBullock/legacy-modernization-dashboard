/**
 * services/AuditService.cfc
 * Single write path for the audit_events table. Every other service that
 * performs a sensitive read or write (ticket status change, approval
 * decision, role change, legacy/modern page view, export, access denial,
 * migration status change) calls log() here instead of writing audit rows
 * itself, so the event taxonomy stays centralized and consistent.
 */
component accessors="true" {

    variables.datasource = "acmeops";

    function init() {
        return this;
    }

    /**
     * Records one audit event. Never throws on a logging failure - a broken
     * audit write must not block the user-facing action that triggered it,
     * but is itself logged to the CFML server log for operator visibility.
     */
    void function log(
        required string eventType,
        numeric userId = 0,
        string resourceType = "",
        string resourceId = "",
        string status = "SUCCESS",
        string detail = ""
    ) {
        try {
            queryExecute(
                "
                INSERT INTO audit_events (event_type, user_id, resource_type, resource_id, status, detail)
                VALUES (:eventType, :userId, :resourceType, :resourceId, :status, :detail)
                ",
                {
                    eventType: { value: arguments.eventType, cfsqltype: "cf_sql_varchar" },
                    userId: { value: arguments.userId, cfsqltype: "cf_sql_integer", null: (arguments.userId == 0) },
                    resourceType: { value: arguments.resourceType, cfsqltype: "cf_sql_varchar" },
                    resourceId: { value: arguments.resourceId, cfsqltype: "cf_sql_varchar" },
                    status: { value: arguments.status, cfsqltype: "cf_sql_varchar" },
                    detail: { value: arguments.detail, cfsqltype: "cf_sql_varchar" }
                },
                { datasource: variables.datasource }
            );
        } catch (any e) {
            writeLog(text = "AuditService.log failed: " & e.message, type = "error", file = "acmeops-audit");
        }
    }

    /**
     * Returns the most recent audit events (default 20, matching
     * v_recent_audit_events), optionally filtered by event type.
     */
    array function listRecent(numeric limit = 20, string eventType = "") {
        var whereClause = len(arguments.eventType) ? "WHERE ae.event_type = :eventType" : "";
        var qry = queryExecute(
            "
            SELECT ae.id, ae.event_type, ae.user_id, u.full_name AS user_name, r.name AS role_name,
                   ae.resource_type, ae.resource_id, ae.status, ae.detail, ae.created_at
            FROM audit_events ae
            LEFT JOIN users u ON u.id = ae.user_id
            LEFT JOIN roles r ON r.id = u.role_id
            #whereClause#
            ORDER BY ae.created_at DESC
            LIMIT :limit
            ",
            {
                limit: { value: arguments.limit, cfsqltype: "cf_sql_integer" },
                eventType: { value: arguments.eventType, cfsqltype: "cf_sql_varchar" }
            },
            { datasource: variables.datasource }
        );
        return queryToAuditArray(qry);
    }

    private array function queryToAuditArray(required query qry) {
        var results = [];
        for (var row in arguments.qry) {
            arrayAppend(results, {
                "id": row.id,
                "eventType": row.event_type,
                "userId": row.user_id,
                "userName": isNull(row.user_name) ? "" : row.user_name,
                "roleName": isNull(row.role_name) ? "" : row.role_name,
                "resourceType": row.resource_type,
                "resourceId": row.resource_id,
                "status": row.status,
                "detail": row.detail,
                "createdAt": dateTimeFormat(row.created_at, "iso")
            });
        }
        return results;
    }

}
