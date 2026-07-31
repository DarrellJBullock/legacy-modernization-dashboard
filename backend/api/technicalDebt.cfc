/**
 * api/technicalDebt.cfc
 * GET /api/technical-debt - technical debt register with severity, impact,
 * recommendation, effort estimate, and refactor priority.
 */
component {

    variables.datasource = "acmeops";

    function handle(required array segments, required string role, required numeric userId, required any sendJson) {
        var qry = queryExecute(
            "
            SELECT id, title, area, severity, business_impact, recommendation,
                   estimated_effort_days, refactor_priority, created_at
            FROM technical_debt_items
            ORDER BY refactor_priority ASC,
                     CASE severity WHEN 'Critical' THEN 1 WHEN 'High' THEN 2 WHEN 'Medium' THEN 3 ELSE 4 END
            ",
            {},
            { datasource: variables.datasource }
        );

        var scoreQry = queryExecute("SELECT * FROM v_technical_debt_score", {}, { datasource: variables.datasource });

        var items = [];
        for (var row in qry) {
            arrayAppend(items, {
                "id": row.id,
                "title": row.title,
                "area": row.area,
                "severity": row.severity,
                "businessImpact": row.business_impact,
                "recommendation": row.recommendation,
                "estimatedEffortDays": row.estimated_effort_days,
                "refactorPriority": row.refactor_priority,
                "createdAt": dateTimeFormat(row.created_at, "iso")
            });
        }

        arguments.sendJson({
            "items": items,
            "count": arrayLen(items),
            "technicalDebtScore": scoreQry.recordCount ? scoreQry.technical_debt_score[1] : 0,
            "totalEstimatedEffortDays": scoreQry.recordCount ? scoreQry.total_estimated_effort_days[1] : 0
        });
    }

}
