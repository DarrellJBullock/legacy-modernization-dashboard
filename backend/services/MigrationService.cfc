/**
 * services/MigrationService.cfc
 * Migration tracker reads/writes, plus the aggregate views that power the
 * dashboard's migration snapshot and legacy risk score cards.
 */
component accessors="true" {

    variables.datasource = "acmeops";
    variables.auditService = "";
    variables.validStatuses = ["Not Started","In Progress","Blocked","Ready for Review","Completed"];

    function init(required services.AuditService auditService) {
        variables.auditService = arguments.auditService;
        return this;
    }

    array function listMigrationItems(string status = "", string riskLevel = "") {
        var conditions = [];
        var params = {};

        if (len(arguments.status)) {
            arrayAppend(conditions, "status = :status");
            params["status"] = { value: arguments.status, cfsqltype: "cf_sql_varchar" };
        }
        if (len(arguments.riskLevel)) {
            arrayAppend(conditions, "risk_level = :riskLevel");
            params["riskLevel"] = { value: arguments.riskLevel, cfsqltype: "cf_sql_varchar" };
        }

        var whereClause = arrayLen(conditions) ? "WHERE " & arrayToList(conditions, " AND ") : "";

        var qry = queryExecute(
            "
            SELECT id, screen_name, legacy_path, modern_route, status, risk_level,
                   owner_name, target_date, percent_complete, notes, updated_at
            FROM migration_items
            #whereClause#
            ORDER BY
                CASE risk_level WHEN 'Critical' THEN 1 WHEN 'High' THEN 2 WHEN 'Medium' THEN 3 ELSE 4 END,
                target_date NULLS LAST
            ",
            params,
            { datasource: variables.datasource }
        );

        return queryToMigrationArray(qry);
    }

    struct function updateStatus(required numeric id, required string status, numeric actingUserId = 0) {
        if (!arrayFindNoCase(variables.validStatuses, arguments.status)) {
            throw(type = "InvalidStatus", message = "'#arguments.status#' is not a valid migration status.");
        }

        if (arguments.status == "Completed") {
            queryExecute(
                "UPDATE migration_items SET status = :status, percent_complete = 100, updated_at = now() WHERE id = :id",
                {
                    status: { value: arguments.status, cfsqltype: "cf_sql_varchar" },
                    id: { value: arguments.id, cfsqltype: "cf_sql_integer" }
                },
                { datasource: variables.datasource }
            );
        } else {
            queryExecute(
                "UPDATE migration_items SET status = :status, updated_at = now() WHERE id = :id",
                {
                    status: { value: arguments.status, cfsqltype: "cf_sql_varchar" },
                    id: { value: arguments.id, cfsqltype: "cf_sql_integer" }
                },
                { datasource: variables.datasource }
            );
        }

        variables.auditService.log(
            eventType = "MIGRATION_STATUS_CHANGED",
            userId = arguments.actingUserId,
            resourceType = "migration_item",
            resourceId = arguments.id,
            detail = "Status changed to '#arguments.status#'."
        );

        var qry = queryExecute(
            "
            SELECT id, screen_name, legacy_path, modern_route, status, risk_level,
                   owner_name, target_date, percent_complete, notes, updated_at
            FROM migration_items WHERE id = :id
            ",
            { id: { value: arguments.id, cfsqltype: "cf_sql_integer" } },
            { datasource: variables.datasource }
        );

        var results = queryToMigrationArray(qry);
        return arrayLen(results) ? results[1] : {};
    }

    struct function getProgressSummary() {
        var qry = queryExecute("SELECT * FROM v_migration_progress", {}, { datasource: variables.datasource });
        if (qry.recordCount == 0) {
            return {};
        }
        return {
            "totalItems": qry.total_items[1],
            "completedItems": qry.completed_items[1],
            "blockedItems": qry.blocked_items[1],
            "inProgressItems": qry.in_progress_items[1],
            "notStartedItems": qry.not_started_items[1],
            "readyForReviewItems": qry.ready_for_review_items[1],
            "avgPercentComplete": qry.avg_percent_complete[1],
            "completedPct": qry.completed_pct[1]
        };
    }

    struct function getLegacyRiskScore() {
        var qry = queryExecute("SELECT * FROM v_legacy_risk_score", {}, { datasource: variables.datasource });
        if (qry.recordCount == 0) {
            return {};
        }
        return {
            "legacyRiskScore": qry.legacy_risk_score[1],
            "criticalCount": qry.critical_count[1],
            "highCount": qry.high_count[1],
            "mediumCount": qry.medium_count[1],
            "lowCount": qry.low_count[1]
        };
    }

    private array function queryToMigrationArray(required query qry) {
        var results = [];
        for (var row in arguments.qry) {
            arrayAppend(results, {
                "id": row.id,
                "screenName": row.screen_name,
                "legacyPath": row.legacy_path,
                "modernRoute": row.modern_route,
                "status": row.status,
                "riskLevel": row.risk_level,
                "ownerName": row.owner_name,
                "targetDate": isNull(row.target_date) ? "" : dateFormat(row.target_date, "yyyy-mm-dd"),
                "percentComplete": row.percent_complete,
                "notes": row.notes,
                "updatedAt": dateTimeFormat(row.updated_at, "iso")
            });
        }
        return results;
    }

}
