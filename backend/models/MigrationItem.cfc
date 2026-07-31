/**
 * models/MigrationItem.cfc
 * Value object for a single legacy-to-modern migration tracker item.
 */
component accessors="true" {

    property name="id" type="numeric";
    property name="screenName" type="string";
    property name="legacyPath" type="string";
    property name="modernRoute" type="string";
    property name="status" type="string";
    property name="riskLevel" type="string";
    property name="ownerName" type="string";
    property name="targetDate" type="string";
    property name="percentComplete" type="numeric";
    property name="notes" type="string";
    property name="updatedAt" type="string";

    struct function toStruct() {
        return {
            "id": variables.id,
            "screenName": variables.screenName,
            "legacyPath": variables.legacyPath,
            "modernRoute": variables.modernRoute,
            "status": variables.status,
            "riskLevel": variables.riskLevel,
            "ownerName": variables.ownerName,
            "targetDate": variables.targetDate,
            "percentComplete": variables.percentComplete,
            "notes": variables.notes,
            "updatedAt": variables.updatedAt
        };
    }

}
