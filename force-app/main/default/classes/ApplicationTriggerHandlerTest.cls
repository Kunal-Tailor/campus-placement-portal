/**
 * @description Unit tests for ApplicationTrigger and ApplicationTriggerHandler.
 *              Covers duplicate prevention (DB & intra-batch), Applied_On__c defaulting,
 *              Placement_Status__c update on Selected, and 200-record bulkification.
 */
@isTest
private class ApplicationTriggerHandlerTest {

    @isTest
    static void testInsertDefaultsAndDuplicatePrevention() {
        List<Student__c> students = TestDataFactory.createStudents(1, 'CSE', 8.5, 0);
        Company__c comp = TestDataFactory.createCompany('Acme Tech', 'Product', 12.0, 7.0, 'CSE;IT');
        Placement_Drive__c drive = TestDataFactory.createDrive(comp.Id, 'Open', 7.0, Date.today().addDays(10));

        // Positive insert
        Application__c app = new Application__c(
            Student__c = students[0].Id,
            Placement_Drive__c = drive.Id
        );
        insert app;

        Application__c inserted = [SELECT Applied_On__c, Status__c FROM Application__c WHERE Id = :app.Id];
        System.assertEquals(Date.today(), inserted.Applied_On__c, 'Applied_On__c should default to today.');
        System.assertEquals('Applied', inserted.Status__c, 'Status__c should default to Applied.');

        // Negative: duplicate against existing DB record
        Application__c dupApp = new Application__c(
            Student__c = students[0].Id,
            Placement_Drive__c = drive.Id
        );
        Test.startTest();
        Database.SaveResult sr = Database.insert(dupApp, false);
        Test.stopTest();

        System.assert(!sr.isSuccess(), 'Duplicate application should be blocked.');
        System.assert(sr.getErrors()[0].getMessage().contains('already applied'), 'Expected duplicate error message.');
    }

    @isTest
    static void testIntraBatchDuplicatePrevention() {
        List<Student__c> students = TestDataFactory.createStudents(1, 'IT', 8.2, 0);
        Company__c comp = TestDataFactory.createCompany('Beta Corp', 'IT Services', 6.5, 6.5, 'CSE;IT');
        Placement_Drive__c drive = TestDataFactory.createDrive(comp.Id, 'Open', 6.5, Date.today().addDays(5));

        List<Application__c> batch = new List<Application__c>{
            new Application__c(Student__c = students[0].Id, Placement_Drive__c = drive.Id),
            new Application__c(Student__c = students[0].Id, Placement_Drive__c = drive.Id)
        };

        Test.startTest();
        List<Database.SaveResult> results = Database.insert(batch, false);
        Test.stopTest();

        System.assert(results[0].isSuccess(), 'First application in batch should succeed.');
        System.assert(!results[1].isSuccess(), 'Second identical application in same batch should fail.');
    }

    @isTest
    static void testBulkSelectionMarksStudentsPlaced() {
        Integer bulkSize = 200;
        List<Student__c> students = TestDataFactory.createStudents(bulkSize, 'CSE', 8.0, 0);
        Company__c comp = TestDataFactory.createCompany('Global Systems', 'Product', 14.0, 7.0, 'CSE;IT;ECE');
        Placement_Drive__c drive = TestDataFactory.createDrive(comp.Id, 'Open', 7.0, Date.today().addDays(15));

        List<Application__c> apps = new List<Application__c>();
        for (Student__c stu : students) {
            apps.add(new Application__c(
                Student__c = stu.Id,
                Placement_Drive__c = drive.Id,
                Status__c = 'Applied'
            ));
        }
        insert apps;

        Test.startTest();
        for (Application__c app : apps) {
            app.Status__c = 'Selected';
        }
        update apps;
        Test.stopTest();

        Integer placedCount = [SELECT COUNT() FROM Student__c WHERE Id IN :students AND Placement_Status__c = 'Placed'];
        System.assertEquals(bulkSize, placedCount, 'All 200 students should be marked Placed.');
    }
}
