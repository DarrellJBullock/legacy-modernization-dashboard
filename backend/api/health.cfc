/**
 * api/health.cfc
 * GET /api/health - liveness check, no auth/role gating.
 */
component {

    function handle(required array segments, required string role, required numeric userId, required any sendJson) {
        arguments.sendJson({
            "status": "ok",
            "service": "acmeops-api",
            "time": dateTimeFormat(now(), "iso")
        });
    }

}
