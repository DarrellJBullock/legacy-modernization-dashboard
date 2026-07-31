/**
 * Application.cfc
 * Root application scope for the AcmeOps CFML backend.
 * Wires request-level routing for the /api/* REST-style endpoints and
 * serves the legacy server-rendered screens under /legacy/*.
 */
component {

    this.name = "AcmeOpsLegacyModernizationDashboard";
    this.applicationTimeout = createTimeSpan(0, 4, 0, 0);
    this.sessionManagement = true;
    this.sessionTimeout = createTimeSpan(0, 2, 0, 0);
    this.setClientCookies = true;

    // Datasource is defined natively via Lucee's this.datasources (rather than
    // CommandBox's server.json CFConfig sync) so the JDBC driver bundle is
    // resolved reliably by Lucee's own extension provider at request time.
    sysEnv = createObject("java", "java.lang.System").getenv();
    dbHost = sysEnv.containsKey("POSTGRES_HOST") ? sysEnv["POSTGRES_HOST"] : "postgres";
    dbPort = sysEnv.containsKey("POSTGRES_PORT") ? sysEnv["POSTGRES_PORT"] : "5432";
    dbName = sysEnv.containsKey("POSTGRES_DB") ? sysEnv["POSTGRES_DB"] : "legacy_modernization";
    dbUser = sysEnv.containsKey("POSTGRES_USER") ? sysEnv["POSTGRES_USER"] : "postgres";
    dbPassword = sysEnv.containsKey("POSTGRES_PASSWORD") ? sysEnv["POSTGRES_PASSWORD"] : "postgres";

    this.datasources["acmeops"] = {
        class: "org.postgresql.Driver",
        bundleName: "org.postgresql.jdbc",
        bundleVersion: "42.5.1",
        connectionString: "jdbc:postgresql://#dbHost#:#dbPort#/#dbName#",
        username: dbUser,
        password: dbPassword
    };
    this.datasource = "acmeops";

    this.mappings["/config"] = expandPath("./config");
    this.mappings["/services"] = expandPath("./services");
    this.mappings["/models"] = expandPath("./models");
    this.mappings["/api"] = expandPath("./api");
    this.mappings["/legacy"] = expandPath("./legacy");

    function onApplicationStart() {
        application.settings = new config.settings();
        application.db = new config.database();

        application.roleService = new services.RoleService();
        application.auditService = new services.AuditService();
        application.userService = new services.UserService(auditService = application.auditService);
        application.ticketService = new services.TicketService(auditService = application.auditService);
        application.approvalService = new services.ApprovalService(auditService = application.auditService);
        application.migrationService = new services.MigrationService(auditService = application.auditService);
        application.exportService = new services.ExportService(auditService = application.auditService);

        return true;
    }

    function onRequestStart(targetPage) {
        // Simple REST-style dispatch: any request under /api/ is routed to the
        // matching CFC method based on path + HTTP verb. This keeps the demo
        // engine-portable without requiring Application.cfc-level framework
        // routing (e.g. FW/1, ColdBox routing DSL) that would obscure the
        // "extract an API from legacy CFML" story for portfolio readers.
        if (findNoCase("/api/", cgi.path_info) or findNoCase("/api/", cgi.script_name)) {
            include "/api/router.cfm";
            abort;
        }
        return true;
    }

    function onSessionStart() {
        session.currentRole = "Admin";
        session.currentUserId = 1;
    }

    function onError(exception, eventName) {
        writeOutput("<h1>AcmeOps Application Error</h1>");
        writeOutput("<p>#encodeForHtml(exception.message)#</p>");
    }

}
