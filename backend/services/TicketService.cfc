/**
 * services/TicketService.cfc
 * Business logic for the ticket workflow: listing/filtering, detail lookup
 * with comments, and status transitions. This is the layer both the legacy
 * legacy/tickets.cfm page and the modern api/tickets.cfc endpoint call into,
 * so behavior stays identical between old and new UIs.
 */
component accessors="true" {

    variables.datasource = "acmeops";
    variables.auditService = "";
    variables.validStatuses = ["New","Open","In Review","Waiting on Approval","Resolved","Closed"];

    function init(required services.AuditService auditService) {
        variables.auditService = arguments.auditService;
        return this;
    }

    array function listTickets(string status = "", string priority = "", string search = "") {
        var conditions = [];
        var params = {};

        if (len(arguments.status)) {
            arrayAppend(conditions, "t.status = :status");
            params["status"] = { value: arguments.status, cfsqltype: "cf_sql_varchar" };
        }
        if (len(arguments.priority)) {
            arrayAppend(conditions, "t.priority = :priority");
            params["priority"] = { value: arguments.priority, cfsqltype: "cf_sql_varchar" };
        }
        if (len(arguments.search)) {
            arrayAppend(conditions, "(t.subject ILIKE :search OR t.ticket_number ILIKE :search)");
            params["search"] = { value: "%" & arguments.search & "%", cfsqltype: "cf_sql_varchar" };
        }

        var whereClause = arrayLen(conditions) ? "WHERE " & arrayToList(conditions, " AND ") : "";

        var qry = queryExecute(
            "
            SELECT t.id, t.ticket_number, t.subject, t.description, t.status, t.priority,
                   t.department_id, d.name AS department_name,
                   t.requested_by_id, ru.full_name AS requested_by_name,
                   t.assigned_to_id, au.full_name AS assigned_to_name,
                   t.sla_due_at, t.sla_breached, t.legacy_source_screen, t.created_at, t.updated_at
            FROM tickets t
            LEFT JOIN departments d ON d.id = t.department_id
            LEFT JOIN users ru ON ru.id = t.requested_by_id
            LEFT JOIN users au ON au.id = t.assigned_to_id
            #whereClause#
            ORDER BY t.created_at DESC
            ",
            params,
            { datasource: variables.datasource }
        );

        return queryToTicketArray(qry);
    }

    struct function getTicketById(required numeric id) {
        var qry = queryExecute(
            "
            SELECT t.id, t.ticket_number, t.subject, t.description, t.status, t.priority,
                   t.department_id, d.name AS department_name,
                   t.requested_by_id, ru.full_name AS requested_by_name,
                   t.assigned_to_id, au.full_name AS assigned_to_name,
                   t.sla_due_at, t.sla_breached, t.legacy_source_screen, t.created_at, t.updated_at
            FROM tickets t
            LEFT JOIN departments d ON d.id = t.department_id
            LEFT JOIN users ru ON ru.id = t.requested_by_id
            LEFT JOIN users au ON au.id = t.assigned_to_id
            WHERE t.id = :id
            ",
            { id: { value: arguments.id, cfsqltype: "cf_sql_integer" } },
            { datasource: variables.datasource }
        );

        if (qry.recordCount == 0) {
            return {};
        }

        var ticket = queryToTicketArray(qry)[1];
        ticket["comments"] = listCommentsForTicket(arguments.id);
        ticket["approval"] = getApprovalForTicket(arguments.id);
        return ticket;
    }

    struct function updateStatus(required numeric id, required string status, numeric actingUserId = 0) {
        if (!arrayFindNoCase(variables.validStatuses, arguments.status)) {
            throw(type = "InvalidStatus", message = "'#arguments.status#' is not a valid ticket status.");
        }

        queryExecute(
            "UPDATE tickets SET status = :status, updated_at = now() WHERE id = :id",
            {
                status: { value: arguments.status, cfsqltype: "cf_sql_varchar" },
                id: { value: arguments.id, cfsqltype: "cf_sql_integer" }
            },
            { datasource: variables.datasource }
        );

        variables.auditService.log(
            eventType = "TICKET_UPDATED",
            userId = arguments.actingUserId,
            resourceType = "ticket",
            resourceId = arguments.id,
            detail = "Status changed to '#arguments.status#'."
        );

        return getTicketById(arguments.id);
    }

    private array function listCommentsForTicket(required numeric ticketId) {
        var qry = queryExecute(
            "
            SELECT c.id, c.author_id, u.full_name AS author_name, c.body, c.created_at
            FROM ticket_comments c
            LEFT JOIN users u ON u.id = c.author_id
            WHERE c.ticket_id = :ticketId
            ORDER BY c.created_at ASC
            ",
            { ticketId: { value: arguments.ticketId, cfsqltype: "cf_sql_integer" } },
            { datasource: variables.datasource }
        );

        var results = [];
        for (var row in qry) {
            arrayAppend(results, {
                "id": row.id,
                "authorId": row.author_id,
                "authorName": isNull(row.author_name) ? "" : row.author_name,
                "body": row.body,
                "createdAt": dateTimeFormat(row.created_at, "iso")
            });
        }
        return results;
    }

    private struct function getApprovalForTicket(required numeric ticketId) {
        var qry = queryExecute(
            "SELECT id, decision, decision_notes, decided_at FROM approvals WHERE ticket_id = :ticketId ORDER BY created_at DESC LIMIT 1",
            { ticketId: { value: arguments.ticketId, cfsqltype: "cf_sql_integer" } },
            { datasource: variables.datasource }
        );
        if (qry.recordCount == 0) {
            return {};
        }
        return {
            "id": qry.id[1],
            "decision": qry.decision[1],
            "decisionNotes": qry.decision_notes[1],
            "decidedAt": isNull(qry.decided_at[1]) ? "" : dateTimeFormat(qry.decided_at[1], "iso")
        };
    }

    private array function queryToTicketArray(required query qry) {
        var results = [];
        for (var row in arguments.qry) {
            arrayAppend(results, {
                "id": row.id,
                "ticketNumber": row.ticket_number,
                "subject": row.subject,
                "description": row.description,
                "status": row.status,
                "priority": row.priority,
                "departmentId": row.department_id,
                "departmentName": isNull(row.department_name) ? "" : row.department_name,
                "requestedById": row.requested_by_id,
                "requestedByName": isNull(row.requested_by_name) ? "" : row.requested_by_name,
                "assignedToId": row.assigned_to_id,
                "assignedToName": isNull(row.assigned_to_name) ? "" : row.assigned_to_name,
                "slaDueAt": isNull(row.sla_due_at) ? "" : dateTimeFormat(row.sla_due_at, "iso"),
                "slaBreached": row.sla_breached ? true : false,
                "legacySourceScreen": row.legacy_source_screen,
                "createdAt": dateTimeFormat(row.created_at, "iso"),
                "updatedAt": dateTimeFormat(row.updated_at, "iso")
            });
        }
        return results;
    }

}
