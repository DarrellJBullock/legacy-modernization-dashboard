/**
 * api/tickets.cfc
 * GET  /api/tickets                 - list, filterable by status/priority/search
 * GET  /api/tickets/{id}            - detail with comments + approval state
 * POST /api/tickets/{id}/status     - update status (audit-logged)
 */
component {

    function handle(required array segments, required string role, required numeric userId, required any sendJson) {
        var svc = application.ticketService;

        if (arrayLen(arguments.segments) == 1) {
            var qs = url;
            var tickets = svc.listTickets(
                status = structKeyExists(qs, "status") ? qs.status : "",
                priority = structKeyExists(qs, "priority") ? qs.priority : "",
                search = structKeyExists(qs, "search") ? qs.search : ""
            );
            arguments.sendJson({ "tickets": tickets, "count": arrayLen(tickets) });
            return;
        }

        var ticketId = val(arguments.segments[2]);

        if (arrayLen(arguments.segments) == 2) {
            var ticket = svc.getTicketById(ticketId);
            if (structIsEmpty(ticket)) {
                arguments.sendJson({ "error": "Ticket #ticketId# not found." }, 404);
                return;
            }
            application.auditService.log(
                eventType = "TICKET_VIEWED",
                userId = arguments.userId,
                resourceType = "ticket",
                resourceId = ticketId
            );
            arguments.sendJson(ticket);
            return;
        }

        if (arrayLen(arguments.segments) == 3 && arguments.segments[3] == "status" && cgi.request_method == "POST") {
            var body = deserializeJSON(toString(getHttpRequestData().content));
            var updated = svc.updateStatus(id = ticketId, status = body.status, actingUserId = arguments.userId);
            arguments.sendJson(updated);
            return;
        }

        arguments.sendJson({ "error": "Unsupported tickets route." }, 404);
    }

}
