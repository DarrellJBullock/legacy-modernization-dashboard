/**
 * models/User.cfc
 * Value object for a synthetic AcmeOps user. Never holds real credentials -
 * this is a role-based demo identity, not an auth record.
 */
component accessors="true" {

    property name="id" type="numeric";
    property name="fullName" type="string";
    property name="email" type="string";
    property name="roleId" type="numeric";
    property name="roleName" type="string";
    property name="departmentId" type="numeric";
    property name="departmentName" type="string";
    property name="isActive" type="boolean";
    property name="createdAt" type="string";

    struct function toStruct() {
        return {
            "id": variables.id,
            "fullName": variables.fullName,
            "email": variables.email,
            "roleId": variables.roleId,
            "roleName": variables.roleName,
            "departmentId": variables.departmentId,
            "departmentName": variables.departmentName,
            "isActive": variables.isActive,
            "createdAt": variables.createdAt
        };
    }

}
