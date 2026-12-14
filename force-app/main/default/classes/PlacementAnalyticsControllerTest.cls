/**
 * @description Unit tests for PlacementAnalyticsController (KPI summary, Drive applicants, and status update).
 */
@isTest
private class PlacementAnalyticsControllerTest {

    @isTest
    static void testKpisAndDriveApplicants() {
        List<Student__c> students = TestDataFactory.createStudents(2, 'CSE', 8.7, 0);
        Company__c comp = TestDataFactory.createCompany('CloudNine', 'Product', 22.0, 7.5, 'CSE;IT');
        Placement_Drive__c drive = TestDataFactory.createDrive(comp.Id, 'Open', 7.5, Date.today().addDays(10));

        Application__c app1 = new Application__c(Student__c = students[0].Id, Placement_Drive__c = drive.Id);
        Application__c app2 = new Application__c(Student__c = students[1].Id, Placement_Drive__c = drive.Id);
        insert new List<Application__c>{ app1, app2 };

        Test.startTest();
        // Update status via controller to Selected -> triggers Student Placed + Offer Flow
        PlacementAnalyticsController.updateApplicationStatus(app1.Id, 'Selected');

        PlacementAnalyticsController.PlacementKPIWrapper kpis = PlacementAnalyticsController.getPlacementKPIs();
        List<PlacementAnalyticsController.ApplicantRow> rows = PlacementAnalyticsController.getDriveApplicants(drive.Id);
        List<PlacementAnalyticsController.ApplicantRow> emptyRows = PlacementAnalyticsController.getDriveApplicants(null);

        Boolean threwInvalid = false;
        try {
            PlacementAnalyticsController.updateApplicationStatus(app2.Id, 'InvalidStatus');
        } catch (AuraHandledException ex) {
            threwInvalid = true;
        }
        Test.stopTest();

        System.assertEquals(2, kpis.totalStudents);
        System.assertEquals(1, kpis.placedStudents);
        System.assertEquals(50.0, kpis.placementRate);
        System.assertEquals(1, kpis.openDrives);
        System.assertEquals(2, rows.size());
        System.assertEquals(0, emptyRows.size());
        System.assert(threwInvalid, 'Invalid status should throw AuraHandledException.');
    }
}
