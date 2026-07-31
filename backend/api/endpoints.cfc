/**
 * api/endpoints.cfc
 * GET /api/endpoints - endpoint catalog for the API Explorer screen,
 * including legacy source and sample response payloads.
 */
component {

    variables.datasource = "acmeops";

    function handle(required array segments, required string role, required numeric userId, required any sendJson) {
        var qry = queryExecute(
            "
            SELECT id, method, path, description, legacy_source, modern_replacement, sample_response
            FROM api_endpoints
            ORDER BY path
            ",
            {},
            { datasource: variables.datasource }
        );

        var items = [];
        for (var row in qry) {
            arrayAppend(items, {
                "id": row.id,
                "method": row.method,
                "path": row.path,
                "description": row.description,
                "legacySource": row.legacy_source,
                "modernReplacement": row.modern_replacement,
                "sampleResponse": isNull(row.sample_response) ? {} : deserializeJSON(row.sample_response)
            });
        }

        arguments.sendJson({ "endpoints": items, "count": arrayLen(items) });
    }

}
