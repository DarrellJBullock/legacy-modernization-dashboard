/**
 * models/Ticket.cfc
 * Lightweight value object for a support ticket row. Services hydrate this
 * from query rows so API responses have a consistent, documented shape
 * instead of raw query structs leaking column-name quirks to the frontend.
 */
component accessors="true" {

    property name="id" type="numeric";
    property name="ticketNumber" type="string";
    property name="subject" type="string";
    property name="description" type="string";
    property name="status" type="string";
    property name="priority" type="string";
    property name="departmentId" type="numeric";
    property name="departmentName" type="string";
    property name="requestedById" type="numeric";
    property name="requestedByName" type="string";
    property name="assignedToId" type="numeric";
    property name="assignedToName" type="string";
    property name="slaDueAt" type="string";
    property name="slaBreached" type="boolean";
    property name="legacySourceScreen" type="string";
    property name="createdAt" type="string";
    property name="updatedAt" type="string";

    function init() {
        variables.slaBreached = false;
        return this;
    }

    struct function toStruct() {
        return {
            "id": variables.id,
            "ticketNumber": variables.ticketNumber,
            "subject": variables.subject,
            "description": variables.description,
            "status": variables.status,
            "priority": variables.priority,
            "departmentId": variables.departmentId,
            "departmentName": variables.departmentName,
            "requestedById": variables.requestedById,
            "requestedByName": variables.requestedByName,
            "assignedToId": variables.assignedToId,
            "assignedToName": variables.assignedToName,
            "slaDueAt": variables.slaDueAt,
            "slaBreached": variables.slaBreached,
            "legacySourceScreen": variables.legacySourceScreen,
            "createdAt": variables.createdAt,
            "updatedAt": variables.updatedAt
        };
    }

}
