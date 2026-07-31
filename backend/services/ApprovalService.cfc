/**
 * services/ApprovalService.cfc
 * Approval workflow: listing pending/decided approvals and recording
 * decisions. Every decision is audit-logged via APPROVAL_CHANGED.
 */
component accessors="true" {

    variables.datasource = "acmeops";
    variables.auditService = "";
    variables.validDecisions = ["Pending", "Approved", "Rejected"];

    function init(required services.AuditService auditService) {
        variables.auditService = arguments.auditService;
        return this;
    }

    array function listApprovals(string decision = "") {
        var whereClause = len(arguments.decision) ? "WHERE a.decision = :decision" : "";
        var params = len(arguments.decision) ? { decision: { value: arguments.decision, cfsqltype: "cf_sql_varchar" } } : {};

        var qry = queryExecute(
            "
            SELECT a.id, a.ticket_id, t.subject AS ticket_subject,
                   a.requested_by_id, ru.full_name AS requested_by_name,
                   a.approver_id, av.full_name AS approver_name,
                   a.decision, a.decision_notes, a.decided_at, a.created_at
            FROM approvals a
            LEFT JOIN tickets t ON t.id = a.ticket_id
            LEFT JOIN users ru ON ru.id = a.requested_by_id
            LEFT JOIN users av ON av.id = a.approver_id
            #whereClause#
            ORDER BY a.created_at DESC
            ",
            params,
            { datasource: variables.datasource }
        );

        return queryToApprovalArray(qry);
    }

    struct function recordDecision(required numeric id, required string decision, string notes = "", numeric actingUserId = 0) {
        if (!arrayFindNoCase(variables.validDecisions, arguments.decision)) {
            throw(type = "InvalidDecision", message = "'#arguments.decision#' is not a valid approval decision.");
        }

        queryExecute(
            "
            UPDATE approvals
            SET decision = :decision, decision_notes = :notes, decided_at = now()
            WHERE id = :id
            ",
            {
                decision: { value: arguments.decision, cfsqltype: "cf_sql_varchar" },
                notes: { value: arguments.notes, cfsqltype: "cf_sql_varchar" },
                id: { value: arguments.id, cfsqltype: "cf_sql_integer" }
            },
            { datasource: variables.datasource }
        );

        variables.auditService.log(
            eventType = "APPROVAL_CHANGED",
            userId = arguments.actingUserId,
            resourceType = "approval",
            resourceId = arguments.id,
            detail = "Decision set to '#arguments.decision#'."
        );

        var qry = queryExecute(
            "
            SELECT a.id, a.ticket_id, t.subject AS ticket_subject,
                   a.requested_by_id, ru.full_name AS requested_by_name,
                   a.approver_id, av.full_name AS approver_name,
                   a.decision, a.decision_notes, a.decided_at, a.created_at
            FROM approvals a
            LEFT JOIN tickets t ON t.id = a.ticket_id
            LEFT JOIN users ru ON ru.id = a.requested_by_id
            LEFT JOIN users av ON av.id = a.approver_id
            WHERE a.id = :id
            ",
            { id: { value: arguments.id, cfsqltype: "cf_sql_integer" } },
            { datasource: variables.datasource }
        );

        var results = queryToApprovalArray(qry);
        return arrayLen(results) ? results[1] : {};
    }

    private array function queryToApprovalArray(required query qry) {
        var results = [];
        for (var row in arguments.qry) {
            arrayAppend(results, {
                "id": row.id,
                "ticketId": row.ticket_id,
                "ticketSubject": isNull(row.ticket_subject) ? "" : row.ticket_subject,
                "requestedById": row.requested_by_id,
                "requestedByName": isNull(row.requested_by_name) ? "" : row.requested_by_name,
                "approverId": row.approver_id,
                "approverName": isNull(row.approver_name) ? "" : row.approver_name,
                "decision": row.decision,
                "decisionNotes": row.decision_notes,
                "decidedAt": isNull(row.decided_at) ? "" : dateTimeFormat(row.decided_at, "iso"),
                "createdAt": dateTimeFormat(row.created_at, "iso")
            });
        }
        return results;
    }

}
