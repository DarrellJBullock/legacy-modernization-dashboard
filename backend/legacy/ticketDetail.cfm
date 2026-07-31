<!---
    legacy/ticketDetail.cfm
    Legacy CFML screen, preserved for modernization comparison.
    Server-rendered ticket detail + inline status update form. See the React
    /tickets/:id route for the modernized replacement.
--->
<cfscript>
    ticketId = val(url.id ?: 0);

    if (structKeyExists(form, "newStatus")) {
        application.ticketService.updateStatus(id = ticketId, status = form.newStatus, actingUserId = session.currentUserId);
    }

    ticket = application.ticketService.getTicketById(ticketId);

    application.auditService.log(
        eventType = "LEGACY_PAGE_VIEWED",
        userId = session.currentUserId,
        resourceType = "legacy_page",
        resourceId = "legacy/ticketDetail.cfm?id=#ticketId#"
    );
</cfscript>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>AcmeOps :: Ticket Detail (Legacy)</title>
    <style>
        body { font-family: Tahoma, Geneva, sans-serif; background:#d9d9d9; color:#111; margin:0; }
        .banner { background:#7a1f1f; color:#fff; padding:6px 12px; font-size:12px; font-weight:bold; }
        .titlebar { background:#003366; color:#fff; padding:10px 16px; font-size:18px; }
        .content { padding:16px; }
        .panel { background:#fff; border:1px solid #999; padding:12px; margin-bottom:14px; }
        table { border-collapse: collapse; width:100%; }
        th, td { border:1px solid #999; padding:4px 8px; font-size:12px; text-align:left; }
        th { background:#c0c0c0; width:180px; }
        select, input[type=submit] { font-size:12px; padding:2px 6px; }
        .comment { border-bottom:1px dashed #ccc; padding:6px 0; font-size:12px; }
    </style>
</head>
<body>
    <div class="banner">Legacy CFML screen, preserved for modernization comparison.</div>
    <div class="titlebar">AcmeOps Internal Systems &raquo; Ticket Detail</div>
    <div class="content">
        <cfif structIsEmpty(ticket)>
            <p>Ticket not found.</p>
        <cfelse>
            <cfoutput>
            <div class="panel">
                <table>
                    <tr><th>Ticket #</th><td>#ticket.ticketNumber#</td></tr>
                    <tr><th>Subject</th><td>#htmlEditFormat(ticket.subject)#</td></tr>
                    <tr><th>Description</th><td>#htmlEditFormat(ticket.description)#</td></tr>
                    <tr><th>Status</th><td>#ticket.status#</td></tr>
                    <tr><th>Priority</th><td>#ticket.priority#</td></tr>
                    <tr><th>Department</th><td>#ticket.departmentName#</td></tr>
                    <tr><th>Requested By</th><td>#ticket.requestedByName#</td></tr>
                    <tr><th>Assigned To</th><td>#ticket.assignedToName#</td></tr>
                    <tr><th>SLA Due</th><td>#ticket.slaDueAt# <cfif ticket.slaBreached>(BREACHED)</cfif></td></tr>
                    <tr>
                        <th>Approval</th>
                        <td><cfif structKeyExists(ticket, "approval") and !structIsEmpty(ticket.approval)>#ticket.approval.decision#<cfelse>No approval on record</cfif></td>
                    </tr>
                </table>
            </div>

            <div class="panel">
                <form method="post" action="ticketDetail.cfm?id=#ticketId#">
                    <label>Update Status:
                        <select name="newStatus">
                            <cfloop array="#['New','Open','In Review','Waiting on Approval','Resolved','Closed']#" index="s">
                                <option value="#s#" #s eq ticket.status ? 'selected' : ''#>#s#</option>
                            </cfloop>
                        </select>
                    </label>
                    <input type="submit" value="Update">
                </form>
            </div>

            <div class="panel">
                <strong>Comments</strong>
                <cfif arrayLen(ticket.comments) eq 0>
                    <p style="font-size:12px;">No comments.</p>
                <cfelse>
                    <cfloop array="#ticket.comments#" index="c">
                        <div class="comment"><strong>#c.authorName#</strong> (#c.createdAt#): #htmlEditFormat(c.body)#</div>
                    </cfloop>
                </cfif>
            </div>

            <p><a href="tickets.cfm">&laquo; Back to Ticket Queue</a></p>
            </cfoutput>
        </cfif>
    </div>
</body>
</html>
