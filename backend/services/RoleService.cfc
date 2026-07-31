/**
 * services/RoleService.cfc
 * Central role-permission matrix for the demo. This is the single source of
 * truth for "who can see what" - the React app mirrors this in
 * lib/roles.ts for client-side UI gating, but the API layer re-checks here
 * so a route can never be reached just by hiding a nav link.
 */
component accessors="true" {

    variables.permissions = {
        "Admin": ["dashboard","tickets","approvals","users","legacy-compare","migration","tech-debt","audit-log","api-explorer"],
        "Engineering Manager": ["dashboard","migration","tech-debt","legacy-compare","api-explorer"],
        "Legacy Maintainer": ["dashboard","legacy-compare","tickets","tech-debt"],
        "Modernization Lead": ["dashboard","migration","legacy-compare","tech-debt","api-explorer"],
        "Support Agent": ["dashboard","tickets","approvals"],
        "Auditor": ["dashboard","audit-log"],
        "Read Only": ["dashboard"]
    };

    function init() {
        return this;
    }

    boolean function canAccess(required string roleName, required string module) {
        if (!structKeyExists(variables.permissions, arguments.roleName)) {
            return false;
        }
        return arrayFindNoCase(variables.permissions[arguments.roleName], arguments.module) > 0;
    }

    array function getModulesForRole(required string roleName) {
        if (!structKeyExists(variables.permissions, arguments.roleName)) {
            return [];
        }
        return variables.permissions[arguments.roleName];
    }

    struct function getFullMatrix() {
        return variables.permissions;
    }

}
