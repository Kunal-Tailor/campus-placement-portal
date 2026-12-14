/**
 * @description Service class exposing eligible placement drives and one-click application
 *              to Lightning Web Components. Runs with sharing to respect org security.
 */
public with sharing class PlacementEligibilityService {

    /**
     * @description Wrapper DTO returned to the eligibleDrives LWC datatable.
     */
    public class DriveWrapper {
        @AuraEnabled public Id driveId;
        @AuraEnabled public String driveName;
        @AuraEnabled public String companyName;
        @AuraEnabled public Decimal packageLPA;
        @AuraEnabled public Date driveDate;
        @AuraEnabled public Decimal minCgpa;

        public DriveWrapper(Placement_Drive__c drive) {
            this.driveId = drive.Id;
            this.driveName = drive.Name;
            this.companyName = drive.Company__r != null ? drive.Company__r.Name : '';
            this.packageLPA = drive.Company__r != null ? drive.Company__r.Package_LPA__c : null;
            this.driveDate = drive.Drive_Date__c;
            this.minCgpa = drive.Min_CGPA__c;
        }
    }

    /**
     * @description Returns Open placement drives that the given student is eligible for
     *              and has not yet applied to.
     * @param studentId Id of the Student__c record.
     * @return List of eligible DriveWrapper records.
     */
    @AuraEnabled(cacheable=true)
    public static List<DriveWrapper> getEligibleDrives(Id studentId) {
        List<DriveWrapper> eligibleDrives = new List<DriveWrapper>();
        if (studentId == null) {
            return eligibleDrives;
        }

        // Fetch student eligibility attributes
        List<Student__c> students = [
            SELECT Id, Branch__c, CGPA__c, Backlogs__c
            FROM Student__c
            WHERE Id = :studentId
            LIMIT 1
        ];
        if (students.isEmpty()) {
            return eligibleDrives;
        }

        Student__c student = students[0];
        Decimal studentCgpa = student.CGPA__c != null ? student.CGPA__c : 0;
        Decimal studentBacklogs = student.Backlogs__c != null ? student.Backlogs__c : 0;

        // Students with active backlogs or missing branch cannot apply to any drive
        if (studentBacklogs > 0 || String.isBlank(student.Branch__c)) {
            return eligibleDrives;
        }

        // Find drives the student has already applied to
        Set<Id> appliedDriveIds = new Set<Id>();
        for (Application__c app : [
            SELECT Placement_Drive__c
            FROM Application__c
            WHERE Student__c = :studentId
        ]) {
            appliedDriveIds.add(app.Placement_Drive__c);
        }

        // Query Open drives meeting the student's CGPA and not yet applied to
        List<Placement_Drive__c> openDrives = [
            SELECT Id, Name, Drive_Date__c, Min_CGPA__c,
                   Company__r.Name, Company__r.Package_LPA__c, Company__r.Allowed_Branches__c
            FROM Placement_Drive__c
            WHERE Status__c = 'Open'
            AND Id NOT IN :appliedDriveIds
            AND (Min_CGPA__c = null OR Min_CGPA__c <= :studentCgpa)
            ORDER BY Drive_Date__c ASC NULLS LAST
        ];

        // Filter by Company Allowed_Branches__c (multi-select picklist stored as semicolon-separated values)
        for (Placement_Drive__c drive : openDrives) {
            if (isBranchAllowed(student.Branch__c, drive.Company__r != null ? drive.Company__r.Allowed_Branches__c : null)) {
                eligibleDrives.add(new DriveWrapper(drive));
            }
        }

        return eligibleDrives;
    }

    /**
     * @description Inserts a new Application__c for the given student and drive.
     *              Surfaces validation or duplicate errors as clean AuraHandledExceptions.
     * @param studentId Id of the Student__c record.
     * @param driveId   Id of the Placement_Drive__c record.
     */
    @AuraEnabled
    public static void applyToDrive(Id studentId, Id driveId) {
        if (studentId == null || driveId == null) {
            throw new AuraHandledException('Student and Placement Drive are required.');
        }

        try {
            Application__c newApp = new Application__c(
                Student__c = studentId,
                Placement_Drive__c = driveId,
                Status__c = 'Applied',
                Applied_On__c = Date.today()
            );
            insert newApp;
        } catch (DmlException ex) {
            throw new AuraHandledException(ex.getDmlMessage(0));
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }

    /**
     * @description Checks whether the student's branch is included in the company's
     *              semicolon-separated Allowed_Branches__c value.
     */
    private static Boolean isBranchAllowed(String studentBranch, String allowedBranches) {
        if (String.isBlank(allowedBranches)) {
            return false;
        }
        Set<String> branchSet = new Set<String>(allowedBranches.split(';'));
        return branchSet.contains(studentBranch);
    }
}
