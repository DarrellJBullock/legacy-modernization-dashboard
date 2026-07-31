/**
 * api/migration.cfc
 * GET  /api/migration            - list, filterable by ?status=&riskLevel=
 * POST /api/migration/{id}/status - update status (audit-logged)
 */
component {

    function handle(required array segments, required string role, required numeric userId, required any sendJson) {
        var svc = application.migrationService;

        if (arrayLen(arguments.segments) == 1) {
            var qs = url;
            var items = svc.listMigrationItems(
                status = structKeyExists(qs, "status") ? qs.status : "",
                riskLevel = structKeyExists(qs, "riskLevel") ? qs.riskLevel : ""
            );
            arguments.sendJson({
                "items": items,
                "count": arrayLen(items),
                "progress": svc.getProgressSummary(),
                "legacyRiskScore": svc.getLegacyRiskScore()
            });
            return;
        }

        var itemId = val(arguments.segments[2]);

        if (arrayLen(arguments.segments) == 3 && arguments.segments[3] == "status" && cgi.request_method == "POST") {
            var body = deserializeJSON(toString(getHttpRequestData().content));
            var updated = svc.updateStatus(id = itemId, status = body.status, actingUserId = arguments.userId);
            arguments.sendJson(updated);
            return;
        }

        arguments.sendJson({ "error": "Unsupported migration route." }, 404);
    }

}
