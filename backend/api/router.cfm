<!---
    api/router.cfm
    Minimal REST-style dispatcher for everything under /api/*. A full CFML
    framework (FW/1, ColdBox) would normally own this, but a hand-rolled
    router keeps the "how do I extract an API from legacy CFML" story
    visible and dependency-free for the portfolio demo.

    Route table lives inline below; each route maps an HTTP verb + path
    pattern to a method on one of the api/*.cfc endpoint components, which
    in turn calls into services/*.cfc for the actual business logic.
--->
<cfsetting enablecfoutputonly="true">
<cfheader name="Access-Control-Allow-Origin" value="#application.settings.getCorsAllowOrigin()#">
<cfheader name="Access-Control-Allow-Methods" value="GET, POST, OPTIONS">
<cfheader name="Access-Control-Allow-Headers" value="Content-Type, X-AcmeOps-Role, X-AcmeOps-User-Id">
<cfcontent type="application/json; charset=utf-8">

<cfif cgi.request_method eq "OPTIONS">
    <cfcontent reset="true"><cfabort>
</cfif>

<cfscript>
    rawPath = len(cgi.path_info) ? cgi.path_info : cgi.script_name;
    apiPos = findNoCase("/api/", rawPath);
    afterApi = mid(rawPath, apiPos + 5, len(rawPath));
    segments = listToArray(afterApi, "/");

    requestHeaders = getHttpRequestData().headers;
    actingRole = structKeyExists(requestHeaders, "X-AcmeOps-Role") && len(trim(requestHeaders["X-AcmeOps-Role"]))
        ? trim(requestHeaders["X-AcmeOps-Role"])
        : "Admin";
    actingUserId = structKeyExists(requestHeaders, "X-AcmeOps-User-Id") ? val(requestHeaders["X-AcmeOps-User-Id"]) : 1;

    function sendJson(required any data, numeric statusCode = 200) {
        cfheader(statuscode = arguments.statusCode);
        writeOutput(serializeJSON(arguments.data));
    }

    function requireModule(required string moduleName) {
        if (!application.roleService.canAccess(actingRole, arguments.moduleName)) {
            application.auditService.log(
                eventType = "ACCESS_DENIED",
                userId = actingUserId,
                resourceType = arguments.moduleName,
                status = "FAILURE",
                detail = "Role '#actingRole#' denied access to module '#arguments.moduleName#'."
            );
            sendJson({ "error": "Access denied for role '#actingRole#' on module '#arguments.moduleName#'." }, 403);
            abort;
        }
        application.auditService.log(
            eventType = "API_ENDPOINT_CALLED",
            userId = actingUserId,
            resourceType = arguments.moduleName,
            resourceId = afterApi,
            detail = "#cgi.request_method# /api/#afterApi#"
        );
    }

    resource = arrayLen(segments) ? segments[1] : "";

    try {
        switch (resource) {

            case "health":
                new api.health().handle(segments, actingRole, actingUserId, sendJson);
                break;

            case "dashboard":
                requireModule("dashboard");
                new api.dashboard().handle(segments, actingRole, actingUserId, sendJson);
                break;

            case "tickets":
                requireModule("tickets");
                new api.tickets().handle(segments, actingRole, actingUserId, sendJson);
                break;

            case "approvals":
                requireModule("approvals");
                new api.approvals().handle(segments, actingRole, actingUserId, sendJson);
                break;

            case "users":
                requireModule("users");
                new api.users().handle(segments, actingRole, actingUserId, sendJson);
                break;

            case "migration":
                requireModule("migration");
                new api.migration().handle(segments, actingRole, actingUserId, sendJson);
                break;

            case "feature-parity":
                requireModule("legacy-compare");
                new api.featureParity().handle(segments, actingRole, actingUserId, sendJson);
                break;

            case "technical-debt":
                requireModule("tech-debt");
                new api.technicalDebt().handle(segments, actingRole, actingUserId, sendJson);
                break;

            case "audit":
                requireModule("audit-log");
                new api.audit().handle(segments, actingRole, actingUserId, sendJson);
                break;

            case "endpoints":
                requireModule("api-explorer");
                new api.endpoints().handle(segments, actingRole, actingUserId, sendJson);
                break;

            case "export":
                new api.export().handle(segments, actingRole, actingUserId, sendJson);
                break;

            default:
                sendJson({ "error": "Unknown API route: /api/#afterApi#" }, 404);
        }
    } catch (any e) {
        sendJson({ "error": "Internal server error", "message": e.message }, 500);
    }
</cfscript>
