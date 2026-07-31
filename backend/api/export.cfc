/**
 * api/export.cfc
 * POST /api/export - generate a CSV export (tickets|migration|audit),
 * audit-logged via EXPORT_CREATED. Body: { "type": "tickets" }
 */
component {

    function handle(required array segments, required string role, required numeric userId, required any sendJson) {
        if (cgi.request_method != "POST") {
            arguments.sendJson({ "error": "POST required." }, 405);
            return;
        }

        var body = deserializeJSON(toString(getHttpRequestData().content));
        var exportType = structKeyExists(body, "type") ? body.type : "";

        try {
            var result = application.exportService.createExport(exportType = exportType, actingUserId = arguments.userId);
            arguments.sendJson(result);
        } catch (InvalidExportType e) {
            arguments.sendJson({ "error": e.message }, 400);
        }
    }

}
