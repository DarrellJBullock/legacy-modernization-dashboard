/**
 * models/Approval.cfc
 * Value object for an approval workflow item tied to a ticket.
 */
component accessors="true" {

    property name="id" type="numeric";
    property name="ticketId" type="numeric";
    property name="ticketSubject" type="string";
    property name="requestedById" type="numeric";
    property name="requestedByName" type="string";
    property name="approverId" type="numeric";
    property name="approverName" type="string";
    property name="decision" type="string";
    property name="decisionNotes" type="string";
    property name="decidedAt" type="string";
    property name="createdAt" type="string";

    struct function toStruct() {
        return {
            "id": variables.id,
            "ticketId": variables.ticketId,
            "ticketSubject": variables.ticketSubject,
            "requestedById": variables.requestedById,
            "requestedByName": variables.requestedByName,
            "approverId": variables.approverId,
            "approverName": variables.approverName,
            "decision": variables.decision,
            "decisionNotes": variables.decisionNotes,
            "decidedAt": variables.decidedAt,
            "createdAt": variables.createdAt
        };
    }

}
