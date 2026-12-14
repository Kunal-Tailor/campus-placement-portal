/**
 * @description Unit tests for PlacementEligibilityService.
 *              Covers eligible drive filtering (status, CGPA, backlogs, branch, already applied)
 *              and applyToDrive success and error handling.
 */
@isTest
private class PlacementEligibilityServiceTest {

    @isTest
    static void testGetEligibleDrivesFiltering() {
        List<Student__c> students = TestDataFactory.createStudents(1, 'CSE', 8.5, 0);
        Student__c cseStudent = students[0];

        List<Student__c> backlogStudents = TestDataFactory.createStudents(1, 'CSE', 8.5, 1);
        Student__c backlogStudent = backlogStudents[0];

        Company__c eligibleComp = TestDataFactory.createCompany('Google', 'Product', 24.0, 8.0, 'CSE;IT');
        Company__c mechOnlyComp = TestDataFactory.createCompany('Core Motors', 'Core', 7.5, 6.5, 'MECH');

        Placement_Drive__c openEligibleDrive = TestDataFactory.createDrive(eligibleComp.Id, 'Open', 8.0, Date.today().addDays(7));
        Placement_Drive__c highCgpaDrive = TestDataFactory.createDrive(eligibleComp.Id, 'Open', 9.2, Date.today().addDays(14));
        Placement_Drive__c closedDrive = TestDataFactory.createDrive(eligibleComp.Id, 'Closed', 7.0, Date.today().addDays(3));
        Placement_Drive__c mechDrive = TestDataFactory.createDrive(mechOnlyComp.Id, 'Open', 6.5, Date.today().addDays(10));

        Test.startTest();
        List<PlacementEligibilityService.DriveWrapper> results = PlacementEligibilityService.getEligibleDrives(cseStudent.Id);
        List<PlacementEligibilityService.DriveWrapper> backlogResults = PlacementEligibilityService.getEligibleDrives(backlogStudent.Id);
        List<PlacementEligibilityService.DriveWrapper> nullResults = PlacementEligibilityService.getEligibleDrives(null);
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Only the one matching Open drive should be returned.');
        System.assertEquals(openEligibleDrive.Id, results[0].driveId, 'Expected openEligibleDrive.');
        System.assertEquals('Google', results[0].companyName);
        System.assertEquals(0, backlogResults.size(), 'Student with backlogs should see 0 eligible drives.');
        System.assertEquals(0, nullResults.size(), 'Null studentId should return empty list.');
    }

    @isTest
    static void testApplyToDriveSuccessAndDuplicateError() {
        List<Student__c> students = TestDataFactory.createStudents(1, 'IT', 8.6, 0);
        Company__c comp = TestDataFactory.createCompany('Infosys', 'IT Services', 7.0, 6.5, 'CSE;IT;ECE');
        Placement_Drive__c drive = TestDataFactory.createDrive(comp.Id, 'Open', 6.5, Date.today().addDays(12));

        Test.startTest();
        PlacementEligibilityService.applyToDrive(students[0].Id, drive.Id);

        // Verify it is excluded from eligible drives now
        List<PlacementEligibilityService.DriveWrapper> afterApply = PlacementEligibilityService.getEligibleDrives(students[0].Id);
        System.assertEquals(0, afterApply.size(), 'Applied drive should no longer appear in eligible drives.');

        // Duplicate apply should throw AuraHandledException
        Boolean threwException = false;
        try {
            PlacementEligibilityService.applyToDrive(students[0].Id, drive.Id);
        } catch (AuraHandledException ex) {
            threwException = true;
        }
        System.assert(threwException, 'Expected AuraHandledException on duplicate apply.');

        // Null parameter check
        Boolean threwNullException = false;
        try {
            PlacementEligibilityService.applyToDrive(null, drive.Id);
        } catch (AuraHandledException ex) {
            threwNullException = true;
        }
        System.assert(threwNullException, 'Expected AuraHandledException for null studentId.');
        Test.stopTest();
    }
}
