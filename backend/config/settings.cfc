/**
 * config/settings.cfc
 * Central application settings, sourced from environment variables so the
 * same image runs unmodified in local Docker Compose or a hosted container.
 */
component accessors="true" {

    property name="appName" type="string";
    property name="environment" type="string";
    property name="corsAllowOrigin" type="string";

    function init() {
        variables.appName = "AcmeOps Legacy Modernization Dashboard";
        variables.environment = len(getEnvVar("CF_ENV")) ? getEnvVar("CF_ENV") : "development";
        variables.corsAllowOrigin = len(getEnvVar("CORS_ALLOW_ORIGIN")) ? getEnvVar("CORS_ALLOW_ORIGIN") : "*";
        return this;
    }

    private string function getEnvVar(required string name) {
        var sysEnv = createObject("java", "java.lang.System").getenv();
        if (sysEnv.containsKey(arguments.name)) {
            return sysEnv[arguments.name];
        }
        return "";
    }

}
