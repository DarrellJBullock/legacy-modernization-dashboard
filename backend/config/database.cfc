/**
 * config/database.cfc
 * Resolves PostgreSQL connection details from DATABASE_URL (or discrete
 * POSTGRES_* vars) and exposes the datasource name registered in the CFML
 * server config. Services never build SQL strings by hand with these
 * values - this component only centralizes connection metadata.
 */
component accessors="true" {

    property name="datasourceName" type="string";
    property name="host" type="string";
    property name="port" type="numeric";
    property name="database" type="string";
    property name="username" type="string";

    function init() {
        variables.datasourceName = "acmeops";
        variables.host = len(getEnvVar("POSTGRES_HOST")) ? getEnvVar("POSTGRES_HOST") : "postgres";
        variables.port = len(getEnvVar("POSTGRES_PORT")) ? val(getEnvVar("POSTGRES_PORT")) : 5432;
        variables.database = len(getEnvVar("POSTGRES_DB")) ? getEnvVar("POSTGRES_DB") : "legacy_modernization";
        variables.username = len(getEnvVar("POSTGRES_USER")) ? getEnvVar("POSTGRES_USER") : "postgres";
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
