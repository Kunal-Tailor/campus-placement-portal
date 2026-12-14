/**
 * @description Controller for Placement Home KPI Summary LWC and Drive Applicants Manager LWC.
 *              Runs with sharing to enforce org record-level security.
 */
public with sharing class PlacementAnalyticsController {

    /**
     * @description Wrapper for Home Page KPI summary metrics.
     */
    public class PlacementKPIWrapper {
        @AuraEnabled public Integer totalStudents;
        @AuraEnabled public Integer placedStudents;
        @AuraEnabled public Decimal placementRate;
        @AuraEnabled public Integer openDrives;
        @AuraEnabled public Integer totalOffers;
        @AuraEnabled public Decimal averagePackageLpa;
        @AuraEnabled public Decimal highestPackageLpa;
    }

    /**
     * @description Wrapper for Drive Applicants datatable rows.
     */
    public class ApplicantRow {
        @AuraEnabled public Id applicationId;
        @AuraEnabled public String applicationName;
        @AuraEnabled public Id studentId;
        @AuraEnabled public String studentName;
        @AuraEnabled public String branch;
        @AuraEnabled public Decimal cgpa;
        @AuraEnabled public String status;
        @AuraEnabled public Date appliedOn;
    }

    private static final Set<String> ALLOWED_STATUSES = new Set<String>{
        'Applied', 'Shortlisted', 'Interview', 'Selected', 'Rejected'
    };

    /**
     * @description Aggregates placement KPIs across Students, Drives, and Offers.
     */
    @AuraEnabled(cacheable=true)
    public static PlacementKPIWrapper getPlacementKPIs() {
        PlacementKPIWrapper kpi = new PlacementKPIWrapper();
        kpi.totalStudents = [SELECT COUNT() FROM Student__c];
        kpi.placedStudents = [SELECT COUNT() FROM Student__c WHERE Placement_Status__c = 'Placed'];
        kpi.placementRate = kpi.totalStudents > 0
            ? ((Decimal.valueOf(kpi.placedStudents) / Decimal.valueOf(kpi.totalStudents)) * 100).setScale(1)
            : 0;
        kpi.openDrives = [SELECT COUNT() FROM Placement_Drive__c WHERE Status__c = 'Open'];

        AggregateResult[] offerStats = [
            SELECT COUNT(Id) cnt, AVG(Package_LPA__c) avgPkg, MAX(Package_LPA__c) maxPkg
            FROM Offer__c
        ];
        if (!offerStats.isEmpty()) {
            kpi.totalOffers = Integer.valueOf(offerStats[0].get('cnt'));
            Decimal avgVal = (Decimal) offerStats[0].get('avgPkg');
            Decimal maxVal = (Decimal) offerStats[0].get('maxPkg');
            kpi.averagePackageLpa = avgVal != null ? avgVal.setScale(2) : 0;
            kpi.highestPackageLpa = maxVal != null ? maxVal.setScale(2) : 0;
        } else {
            kpi.totalOffers = 0;
            kpi.averagePackageLpa = 0;
            kpi.highestPackageLpa = 0;
        }
        return kpi;
    }

    /**
     * @description Returns all applications for a given Placement Drive.
     */
    @AuraEnabled(cacheable=true)
    public static List<ApplicantRow> getDriveApplicants(Id driveId) {
        List<ApplicantRow> rows = new List<ApplicantRow>();
        if (driveId == null) {
            return rows;
        }

        for (Application__c app : [
            SELECT Id, Name, Status__c, Applied_On__c,
                   Student__c, Student__r.Name, Student__r.Branch__c, Student__r.CGPA__c
            FROM Application__c
            WHERE Placement_Drive__c = :driveId
            ORDER BY Applied_On__c DESC, Name ASC
        ]) {
            ApplicantRow row = new ApplicantRow();
            row.applicationId = app.Id;
            row.applicationName = app.Name;
            row.studentId = app.Student__c;
            row.studentName = app.Student__r != null ? app.Student__r.Name : '';
            row.branch = app.Student__r != null ? app.Student__r.Branch__c : '';
            row.cgpa = app.Student__r != null ? app.Student__r.CGPA__c : null;
            row.status = app.Status__c;
            row.appliedOn = app.Applied_On__c;
            rows.add(row);
        }
        return rows;
    }

    /**
     * @description Updates an Application__c record's Status__c from the Drive Applicants LWC.
     */
    @AuraEnabled
    public static void updateApplicationStatus(Id applicationId, String newStatus) {
        if (applicationId == null || !ALLOWED_STATUSES.contains(newStatus)) {
            throw new AuraHandledException('Valid Application ID and Status are required.');
        }

        try {
            Application__c appToUpdate = new Application__c(
                Id = applicationId,
                Status__c = newStatus
            );
            update appToUpdate;
        } catch (DmlException ex) {
            throw new AuraHandledException(ex.getDmlMessage(0));
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }
}
