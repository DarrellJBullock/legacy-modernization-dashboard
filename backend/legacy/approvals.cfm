<!---
    legacy/approvals.cfm
    Legacy CFML screen, preserved for modernization comparison.
    Server-rendered approval queue with inline approve/reject postback.
    See the React /approvals route for the modernized replacement.
--->
<cfscript>
    if (structKeyExists(form, "approvalId") and structKeyExists(form, "decision")) {
        application.approvalService.recordDecision(
            id = val(form.approvalId),
            decision = form.decision,
            notes = structKeyExists(form, "notes") ? form.notes : "",
            actingUserId = session.currentUserId
        );
    }

    approvals = application.approvalService.listApprovals();

    application.auditService.log(
        eventType = "LEGACY_PAGE_VIEWED",
        userId = session.currentUserId,
        resourceType = "legacy_page",
        resourceId = "legacy/approvals.cfm"
    );
</cfscript>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>AcmeOps :: Approvals (Legacy)</title>
    <style>
        body { font-family: Tahoma, Geneva, sans-serif; background:#d9d9d9; color:#111; margin:0; }
        .banner { background:#7a1f1f; color:#fff; padding:6px 12px; font-size:12px; font-weight:bold; }
        .titlebar { background:#003366; color:#fff; padding:10px 16px; font-size:18px; }
        .content { padding:16px; }
        table { border-collapse: collapse; width:100%; background:#fff; }
        th, td { border:1px solid #999; padding:4px 8px; font-size:12px; text-align:left; vertical-align:top; }
        th { background:#c0c0c0; }
        tr:nth-child(even) { background:#f0f0f0; }
        .dec-Approved { color:#1f6b1f; font-weight:bold; }
        .dec-Rejected { color:#7a1f1f; font-weight:bold; }
        .dec-Pending { color:#a15c00; font-weight:bold; }
        input[type=submit] { font-size:11px; }
    </style>
</head>
<body>
    <div class="banner">Legacy CFML screen, preserved for modernization comparison.</div>
    <div class="titlebar">AcmeOps Internal Systems &raquo; Approvals</div>
    <div class="content">
        <table>
            <tr>
                <th>Ticket</th><th>Requested By</th><th>Approver</th><th>Decision</th><th>Notes</th><th>Action</th>
            </tr>
            <cfoutput>
            <cfloop array="#approvals#" index="a">
                <tr>
                    <td>#htmlEditFormat(a.ticketSubject)#</td>
                    <td>#a.requestedByName#</td>
                    <td>#a.approverName#</td>
                    <td class="dec-#a.decision#">#a.decision#</td>
                    <td>#htmlEditFormat(a.decisionNotes)#</td>
                    <td>
                        <cfif a.decision eq "Pending">
                        <form method="post" action="approvals.cfm" style="margin:0;">
                            <input type="hidden" name="approvalId" value="#a.id#">
                            <input type="hidden" name="notes" value="Decided from legacy screen.">
                            <input type="submit" name="decision" value="Approved">
                            <input type="submit" name="decision" value="Rejected">
                        </form>
                        </cfif>
                    </td>
                </tr>
            </cfloop>
            </cfoutput>
        </table>
    </div>
</body>
</html>
