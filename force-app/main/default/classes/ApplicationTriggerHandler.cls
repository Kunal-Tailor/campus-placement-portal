/**
 * @description Handler class for ApplicationTrigger.
 *              Enforces duplicate prevention, default Applied_On__c date,
 *              and updates Student__c.Placement_Status__c when an application is Selected.
 */
public with sharing class ApplicationTriggerHandler {

    /**
     * @description Runs before insert to default Applied_On__c and block duplicate applications.
     * @param newApps List of new Application__c records being inserted.
     */
    public static void handleBeforeInsert(List<Application__c> newApps) {
        // Default Applied_On__c to today when not explicitly provided
        for (Application__c app : newApps) {
            if (app.Applied_On__c == null) {
                app.Applied_On__c = Date.today();
            }
        }
        preventDuplicateApplications(newApps, null);
    }

    /**
     * @description Runs before update to block duplicates if Student or Drive changes.
     * @param newApps List of updated Application__c records.
     * @param oldMap  Map of prior Application__c records keyed by Id.
     */
    public static void handleBeforeUpdate(List<Application__c> newApps, Map<Id, Application__c> oldMap) {
        List<Application__c> changedApps = new List<Application__c>();
        for (Application__c app : newApps) {
            Application__c oldApp = oldMap.get(app.Id);
            if (app.Student__c != oldApp.Student__c || app.Placement_Drive__c != oldApp.Placement_Drive__c) {
                changedApps.add(app);
            }
        }
        if (!changedApps.isEmpty()) {
            preventDuplicateApplications(changedApps, oldMap);
        }
    }

    /**
     * @description Runs after update to mark Students as Placed when Status__c becomes Selected.
     * @param newApps List of updated Application__c records.
     * @param oldMap  Map of prior Application__c records keyed by Id.
     */
    public static void handleAfterUpdate(List<Application__c> newApps, Map<Id, Application__c> oldMap) {
        Set<Id> selectedStudentIds = new Set<Id>();

        // Collect Student IDs whose application status just transitioned to Selected
        for (Application__c app : newApps) {
            Application__c oldApp = oldMap.get(app.Id);
            if (app.Status__c == 'Selected' && oldApp.Status__c != 'Selected' && app.Student__c != null) {
                selectedStudentIds.add(app.Student__c);
            }
        }

        if (selectedStudentIds.isEmpty()) {
            return;
        }

        // Query only students not yet marked Placed to avoid unnecessary DML
        List<Student__c> studentsToUpdate = new List<Student__c>();
        for (Student__c stu : [
            SELECT Id, Placement_Status__c
            FROM Student__c
            WHERE Id IN :selectedStudentIds
            AND Placement_Status__c != 'Placed'
        ]) {
            stu.Placement_Status__c = 'Placed';
            studentsToUpdate.add(stu);
        }

        if (!studentsToUpdate.isEmpty()) {
            update studentsToUpdate;
        }
    }

    /**
     * @description Prevents duplicate (Student__c + Placement_Drive__c) applications both
     *              against existing database records and within the same DML batch.
     * @param apps   Applications to validate.
     * @param oldMap Optional oldMap for updates (null on insert).
     */
    private static void preventDuplicateApplications(List<Application__c> apps, Map<Id, Application__c> oldMap) {
        Set<Id> studentIds = new Set<Id>();
        Set<Id> driveIds = new Set<Id>();

        for (Application__c app : apps) {
            if (app.Student__c != null && app.Placement_Drive__c != null) {
                studentIds.add(app.Student__c);
                driveIds.add(app.Placement_Drive__c);
            }
        }

        if (studentIds.isEmpty() || driveIds.isEmpty()) {
            return;
        }

        // Build a set of existing composite keys (StudentId-DriveId) from the database
        Set<String> existingKeys = new Set<String>();
        for (Application__c existing : [
            SELECT Id, Student__c, Placement_Drive__c
            FROM Application__c
            WHERE Student__c IN :studentIds
            AND Placement_Drive__c IN :driveIds
        ]) {
            existingKeys.add(buildKey(existing.Student__c, existing.Placement_Drive__c));
        }

        // Track keys seen within the current batch to catch intra-batch duplicates
        Set<String> batchKeys = new Set<String>();
        for (Application__c app : apps) {
            if (app.Student__c == null || app.Placement_Drive__c == null) {
                continue;
            }
            String key = buildKey(app.Student__c, app.Placement_Drive__c);
            if (existingKeys.contains(key) || batchKeys.contains(key)) {
                app.addError('This student has already applied to this placement drive.');
            } else {
                batchKeys.add(key);
            }
        }
    }

    /**
     * @description Builds a composite key from Student Id and Placement Drive Id.
     */
    private static String buildKey(Id studentId, Id driveId) {
        return String.valueOf(studentId) + '-' + String.valueOf(driveId);
    }
}
