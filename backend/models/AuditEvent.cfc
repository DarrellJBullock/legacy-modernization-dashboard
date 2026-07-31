/**
 * models/AuditEvent.cfc
 * Value object for an immutable audit log entry.
 */
component accessors="true" {

    property name="id" type="numeric";
    property name="eventType" type="string";
    property name="userId" type="numeric";
    property name="userName" type="string";
    property name="roleName" type="string";
    property name="resourceType" type="string";
    property name="resourceId" type="string";
    property name="status" type="string";
    property name="detail" type="string";
    property name="createdAt" type="string";

    struct function toStruct() {
        return {
            "id": variables.id,
            "eventType": variables.eventType,
            "userId": variables.userId,
            "userName": variables.userName,
            "roleName": variables.roleName,
            "resourceType": variables.resourceType,
            "resourceId": variables.resourceId,
            "status": variables.status,
            "detail": variables.detail,
            "createdAt": variables.createdAt
        };
    }

}
