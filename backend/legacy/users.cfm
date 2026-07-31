<!---
    legacy/users.cfm
    Legacy CFML screen, preserved for modernization comparison.
    Server-rendered user directory showing raw role_id, no access summary.
    See the React /users route for the modernized replacement.
--->
<cfscript>
    users = application.userService.listUsers();

    application.auditService.log(
        eventType = "LEGACY_PAGE_VIEWED",
        userId = session.currentUserId,
        resourceType = "legacy_page",
        resourceId = "legacy/users.cfm"
    );
</cfscript>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>AcmeOps :: Users (Legacy)</title>
    <style>
        body { font-family: Tahoma, Geneva, sans-serif; background:#d9d9d9; color:#111; margin:0; }
        .banner { background:#7a1f1f; color:#fff; padding:6px 12px; font-size:12px; font-weight:bold; }
        .titlebar { background:#003366; color:#fff; padding:10px 16px; font-size:18px; }
        .content { padding:16px; }
        table { border-collapse: collapse; width:100%; background:#fff; }
        th, td { border:1px solid #999; padding:4px 8px; font-size:12px; text-align:left; }
        th { background:#c0c0c0; }
        tr:nth-child(even) { background:#f0f0f0; }
        .inactive { color:#999; font-style:italic; }
    </style>
</head>
<body>
    <div class="banner">Legacy CFML screen, preserved for modernization comparison.</div>
    <div class="titlebar">AcmeOps Internal Systems &raquo; Users</div>
    <div class="content">
        <table>
            <tr><th>ID</th><th>Full Name</th><th>Email</th><th>Role ID</th><th>Department</th><th>Active</th></tr>
            <cfoutput>
            <cfloop array="#users#" index="u">
                <tr class="#u.isActive ? '' : 'inactive'#">
                    <td>#u.id#</td>
                    <td>#htmlEditFormat(u.fullName)#</td>
                    <td>#htmlEditFormat(u.email)#</td>
                    <td>#u.roleId# <span style="color:#888;">(#u.roleName#)</span></td>
                    <td>#u.departmentName#</td>
                    <td>#u.isActive ? "Y" : "N"#</td>
                </tr>
            </cfloop>
            </cfoutput>
        </table>
        <p style="font-size:11px;color:#555;">Note: legacy screen exposes raw role_id with no access summary. See React /users for role badges and access summary.</p>
    </div>
</body>
</html>
