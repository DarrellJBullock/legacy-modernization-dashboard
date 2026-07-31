/**
 * api/approvals.cfc
 * GET  /api/approvals               - list, filterable by ?decision=
 * POST /api/approvals/{id}/decision - approve/reject (audit-logged)
 */
component {

    function handle(required array segments, required string role, required numeric userId, required any sendJson) {
        var svc = application.approvalService;

        if (arrayLen(arguments.segments) == 1) {
            var qs = url;
            var approvals = svc.listApprovals(decision = structKeyExists(qs, "decision") ? qs.decision : "");
            arguments.sendJson({ "approvals": approvals, "count": arrayLen(approvals) });
            return;
        }

        var approvalId = val(arguments.segments[2]);

        if (arrayLen(arguments.segments) == 3 && arguments.segments[3] == "decision" && cgi.request_method == "POST") {
            var body = deserializeJSON(toString(getHttpRequestData().content));
            var updated = svc.recordDecision(
                id = approvalId,
                decision = body.decision,
                notes = structKeyExists(body, "notes") ? body.notes : "",
                actingUserId = arguments.userId
            );
            arguments.sendJson(updated);
            return;
        }

        arguments.sendJson({ "error": "Unsupported approvals route." }, 404);
    }

}
