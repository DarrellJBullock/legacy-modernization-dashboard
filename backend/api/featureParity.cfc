/**
 * api/featureParity.cfc
 * GET /api/feature-parity - legacy vs modern feature comparison matrix.
 */
component {

    variables.datasource = "acmeops";

    function handle(required array segments, required string role, required numeric userId, required any sendJson) {
        var qry = queryExecute(
            "
            SELECT id, feature_name, legacy_screen, modern_screen, legacy_supported,
                   modern_supported, parity_status, notes
            FROM feature_parity_items
            ORDER BY
                CASE parity_status WHEN 'Gap' THEN 1 WHEN 'Planned' THEN 2 WHEN 'Improved' THEN 3 ELSE 4 END,
                feature_name
            ",
            {},
            { datasource: variables.datasource }
        );

        var summary = queryExecute("SELECT * FROM v_feature_parity_summary", {}, { datasource: variables.datasource });

        var items = [];
        for (var row in qry) {
            arrayAppend(items, {
                "id": row.id,
                "featureName": row.feature_name,
                "legacyScreen": row.legacy_screen,
                "modernScreen": row.modern_screen,
                "legacySupported": row.legacy_supported ? true : false,
                "modernSupported": row.modern_supported ? true : false,
                "parityStatus": row.parity_status,
                "notes": row.notes
            });
        }

        arguments.sendJson({
            "items": items,
            "count": arrayLen(items),
            "summary": summary.recordCount ? {
                "parity": summary.parity_count[1],
                "improved": summary.improved_count[1],
                "gap": summary.gap_count[1],
                "planned": summary.planned_count[1],
                "total": summary.total_count[1]
            } : {}
        });
    }

}
