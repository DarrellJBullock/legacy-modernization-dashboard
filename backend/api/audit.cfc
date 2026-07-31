/**
 * api/audit.cfc
 * GET /api/audit - audit log, filterable by ?eventType=&limit=
 */
component {

    function handle(required array segments, required string role, required numeric userId, required any sendJson) {
        var qs = url;
        var limit = structKeyExists(qs, "limit") ? val(qs.limit) : 50;
        var eventType = structKeyExists(qs, "eventType") ? qs.eventType : "";

        var events = application.auditService.listRecent(limit = limit, eventType = eventType);
        arguments.sendJson({ "events": events, "count": arrayLen(events) });
    }

}
