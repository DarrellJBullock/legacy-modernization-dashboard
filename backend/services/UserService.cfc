/**
 * services/UserService.cfc
 * Reads for the synthetic user directory. Users are demo identities only -
 * no authentication or credential storage lives here.
 */
component accessors="true" {

    variables.datasource = "acmeops";
    variables.auditService = "";

    function init(required services.AuditService auditService) {
        variables.auditService = arguments.auditService;
        return this;
    }

    array function listUsers() {
        var qry = queryExecute(
            "
            SELECT u.id, u.full_name, u.email, u.role_id, r.name AS role_name,
                   u.department_id, d.name AS department_name, u.is_active, u.created_at
            FROM users u
            LEFT JOIN roles r ON r.id = u.role_id
            LEFT JOIN departments d ON d.id = u.department_id
            ORDER BY u.full_name
            ",
            {},
            { datasource: variables.datasource }
        );

        var results = [];
        for (var row in qry) {
            arrayAppend(results, {
                "id": row.id,
                "fullName": row.full_name,
                "email": row.email,
                "roleId": row.role_id,
                "roleName": row.role_name,
                "departmentId": row.department_id,
                "departmentName": isNull(row.department_name) ? "" : row.department_name,
                "isActive": row.is_active ? true : false,
                "createdAt": dateTimeFormat(row.created_at, "iso")
            });
        }
        return results;
    }

    struct function getUserById(required numeric id) {
        var qry = queryExecute(
            "
            SELECT u.id, u.full_name, u.email, u.role_id, r.name AS role_name,
                   u.department_id, d.name AS department_name, u.is_active, u.created_at
            FROM users u
            LEFT JOIN roles r ON r.id = u.role_id
            LEFT JOIN departments d ON d.id = u.department_id
            WHERE u.id = :id
            ",
            { id: { value: arguments.id, cfsqltype: "cf_sql_integer" } },
            { datasource: variables.datasource }
        );

        if (qry.recordCount == 0) {
            return {};
        }

        return {
            "id": qry.id[1],
            "fullName": qry.full_name[1],
            "email": qry.email[1],
            "roleId": qry.role_id[1],
            "roleName": qry.role_name[1],
            "departmentId": qry.department_id[1],
            "departmentName": isNull(qry.department_name[1]) ? "" : qry.department_name[1],
            "isActive": qry.is_active[1] ? true : false,
            "createdAt": dateTimeFormat(qry.created_at[1], "iso")
        };
    }

    array function listRoles() {
        var qry = queryExecute(
            "SELECT id, name, description FROM roles ORDER BY id",
            {},
            { datasource: variables.datasource }
        );
        var results = [];
        for (var row in qry) {
            arrayAppend(results, { "id": row.id, "name": row.name, "description": row.description });
        }
        return results;
    }

}
