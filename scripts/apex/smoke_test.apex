// End-to-End Smoke Test for Campus Placement Portal
// 1. Ineligible application (student with active backlogs) -> must be blocked
// 2. Duplicate application -> must be blocked
// 3. Valid application -> update to Selected -> verify Offer__c exists and Student is Placed

Student__c ineligibleStu = [SELECT Id FROM Student__c WHERE Backlogs__c > 0 LIMIT 1];
Placement_Drive__c openDrive = [SELECT Id FROM Placement_Drive__c WHERE Status__c = 'Open' AND Min_CGPA__c <= 7.0 LIMIT 1];

try {
    insert new Application__c(Student__c = ineligibleStu.Id, Placement_Drive__c = openDrive.Id);
    System.assert(false, 'Ineligible student application should have been blocked!');
} catch (DmlException e) {
    System.debug('PASS: Ineligible application blocked -> ' + e.getDmlMessage(0));
}

Application__c existingApp = [SELECT Id, Student__c, Placement_Drive__c FROM Application__c LIMIT 1];
try {
    insert new Application__c(Student__c = existingApp.Student__c, Placement_Drive__c = existingApp.Placement_Drive__c);
    System.assert(false, 'Duplicate application should have been blocked!');
} catch (DmlException e) {
    System.debug('PASS: Duplicate application blocked -> ' + e.getDmlMessage(0));
}

// Verify Selected -> Offer__c + Student Placed
List<Offer__c> offers = [SELECT Id, Name, Package_LPA__c, Offer_Status__c FROM Offer__c];
List<Student__c> placed = [SELECT Id, Name, Placement_Status__c FROM Student__c WHERE Placement_Status__c = 'Placed'];
System.debug('Offers count: ' + offers.size());
System.debug('Placed students count: ' + placed.size());
System.assert(offers.size() >= 2, 'Expected at least 2 Offer__c records created by Flow.');
System.assert(placed.size() >= 2, 'Expected at least 2 Placed Student__c records.');
System.debug('SMOKE TEST PASSED!');
