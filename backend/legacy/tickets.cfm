<!---
    legacy/tickets.cfm
    Legacy CFML screen, preserved for modernization comparison.
    Server-rendered ticket queue. This is the "before" screen; see the React
    /tickets route for the modernized replacement built on the same
    TicketService used here.
--->
<cfscript>
    application.auditService.log(
        eventType = "LEGACY_PAGE_VIEWED",
        userId = session.currentUserId,
        resourceType = "legacy_page",
        resourceId = "legacy/tickets.cfm"
    );
    filterStatus = structKeyExists(url, "status") ? url.status : "";
    tickets = application.ticketService.listTickets(status = filterStatus);
</cfscript>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>AcmeOps :: Ticket Queue (Legacy)</title>
    <style>
        body { font-family: Tahoma, Geneva, sans-serif; background:#d9d9d9; color:#111; margin:0; }
        .banner { background:#7a1f1f; color:#fff; padding:6px 12px; font-size:12px; font-weight:bold; }
        .titlebar { background:#003366; color:#fff; padding:10px 16px; font-size:18px; }
        .content { padding:16px; }
        table { border-collapse: collapse; width:100%; background:#fff; }
        th, td { border:1px solid #999; padding:4px 8px; font-size:12px; text-align:left; }
        th { background:#c0c0c0; }
        tr:nth-child(even) { background:#f0f0f0; }
        a { color:#0033aa; }
        .filters { margin-bottom:10px; font-size:12px; }
        .pri-Critical { color:#7a1f1f; font-weight:bold; }
        .pri-High { color:#a15c00; font-weight:bold; }
        .sla-breach { background:#ffd6d6 !important; }
    </style>
</head>
<body>
    <div class="banner">Legacy CFML screen, preserved for modernization comparison.</div>
    <div class="titlebar">AcmeOps Internal Systems &raquo; Ticket Queue</div>
    <div class="content">
        <div class="filters">
            Filter by status:
            <a href="tickets.cfm">All</a> |
            <a href="tickets.cfm?status=Open">Open</a> |
            <a href="tickets.cfm?status=In+Review">In Review</a> |
            <a href="tickets.cfm?status=Waiting+on+Approval">Waiting on Approval</a> |
            <a href="tickets.cfm?status=Resolved">Resolved</a> |
            <a href="tickets.cfm?status=Closed">Closed</a>
        </div>
        <table>
            <tr>
                <th>Ticket #</th><th>Subject</th><th>Status</th><th>Priority</th>
                <th>Department</th><th>Assigned To</th><th>SLA Due</th><th></th>
            </tr>
            <cfoutput>
            <cfloop array="#tickets#" index="t">
                <tr class="#t.slaBreached ? 'sla-breach' : ''#">
                    <td>#t.ticketNumber#</td>
                    <td>#htmlEditFormat(t.subject)#</td>
                    <td>#t.status#</td>
                    <td class="pri-#t.priority#">#t.priority#</td>
                    <td>#t.departmentName#</td>
                    <td>#t.assignedToName#</td>
                    <td>#t.slaDueAt#</td>
                    <td><a href="ticketDetail.cfm?id=#t.id#">View</a></td>
                </tr>
            </cfloop>
            </cfoutput>
        </table>
        <p style="font-size:11px;color:#555;">#arrayLen(tickets)# ticket(s) shown. Powered by TicketService.cfc (shared with the modern API).</p>
    </div>
</body>
</html>
