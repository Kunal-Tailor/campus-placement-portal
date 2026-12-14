/**
 * @description Unit tests for OfferTrigger and OfferTriggerHandler.
 *              Verifies single-accepted-offer enforcement per student (DB and intra-batch).
 */
@isTest
private class OfferTriggerHandlerTest {

    @isTest
    static void testSingleAcceptedOfferPerStudent() {
        List<Student__c> students = TestDataFactory.createStudents(1, 'CSE', 8.9, 0);
        Company__c comp1 = TestDataFactory.createCompany('Alpha Tech', 'Product', 18.0, 7.0, 'CSE;IT');
        Company__c comp2 = TestDataFactory.createCompany('Beta Tech', 'Product', 20.0, 7.0, 'CSE;IT');
        Placement_Drive__c drive1 = TestDataFactory.createDrive(comp1.Id, 'Open', 7.0, Date.today().addDays(5));
        Placement_Drive__c drive2 = TestDataFactory.createDrive(comp2.Id, 'Open', 7.0, Date.today().addDays(10));

        Application__c app1 = new Application__c(Student__c = students[0].Id, Placement_Drive__c = drive1.Id);
        Application__c app2 = new Application__c(Student__c = students[0].Id, Placement_Drive__c = drive2.Id);
        insert new List<Application__c>{ app1, app2 };

        Offer__c offer1 = new Offer__c(
            Application__c = app1.Id,
            Package_LPA__c = 18.0,
            Joining_Date__c = Date.today().addDays(60),
            Offer_Status__c = 'Accepted'
        );
        insert offer1;

        // Second Accepted offer for same student should be blocked
        Offer__c offer2 = new Offer__c(
            Application__c = app2.Id,
            Package_LPA__c = 20.0,
            Joining_Date__c = Date.today().addDays(60),
            Offer_Status__c = 'Issued'
        );
        insert offer2;

        Test.startTest();
        offer2.Offer_Status__c = 'Accepted';
        Database.SaveResult sr = Database.update(offer2, false);
        Test.stopTest();

        System.assert(!sr.isSuccess(), 'Second Accepted offer for the same student must be blocked.');
        System.assert(sr.getErrors()[0].getMessage().contains('already accepted'), 'Expected single accepted offer error.');
    }

    @isTest
    static void testIntraBatchDuplicateAcceptedOfferBlocked() {
        List<Student__c> students = TestDataFactory.createStudents(1, 'IT', 8.5, 0);
        Company__c comp1 = TestDataFactory.createCompany('Gamma Labs', 'Startup', 15.0, 7.0, 'CSE;IT');
        Company__c comp2 = TestDataFactory.createCompany('Delta Labs', 'Startup', 16.0, 7.0, 'CSE;IT');
        Placement_Drive__c drive1 = TestDataFactory.createDrive(comp1.Id, 'Open', 7.0, Date.today().addDays(5));
        Placement_Drive__c drive2 = TestDataFactory.createDrive(comp2.Id, 'Open', 7.0, Date.today().addDays(10));

        Application__c app1 = new Application__c(Student__c = students[0].Id, Placement_Drive__c = drive1.Id);
        Application__c app2 = new Application__c(Student__c = students[0].Id, Placement_Drive__c = drive2.Id);
        insert new List<Application__c>{ app1, app2 };

        List<Offer__c> batch = new List<Offer__c>{
            new Offer__c(Application__c = app1.Id, Package_LPA__c = 15.0, Joining_Date__c = Date.today().addDays(30), Offer_Status__c = 'Accepted'),
            new Offer__c(Application__c = app2.Id, Package_LPA__c = 16.0, Joining_Date__c = Date.today().addDays(30), Offer_Status__c = 'Accepted')
        };

        Test.startTest();
        List<Database.SaveResult> results = Database.insert(batch, false);
        Test.stopTest();

        System.assert(results[0].isSuccess(), 'First accepted offer in batch should succeed.');
        System.assert(!results[1].isSuccess(), 'Second accepted offer in same batch should fail.');
    }
}
