/**
 * api/users.cfc
 * GET /api/users - synthetic user directory with role and department.
 */
component {

    function handle(required array segments, required string role, required numeric userId, required any sendJson) {
        var svc = application.userService;

        if (arrayLen(arguments.segments) == 1) {
            arguments.sendJson({ "users": svc.listUsers(), "roles": svc.listRoles() });
            return;
        }

        var targetId = val(arguments.segments[2]);
        var found = svc.getUserById(targetId);
        if (structIsEmpty(found)) {
            arguments.sendJson({ "error": "User #targetId# not found." }, 404);
            return;
        }
        arguments.sendJson(found);
    }

}
