// Marks 2 Interview applications as Selected so the Offer Flow fires and Students become Placed
List<Application__c> appsToSelect = [
    SELECT Id, Status__c
    FROM Application__c
    WHERE Status__c = 'Interview'
    LIMIT 2
];
for (Application__c app : appsToSelect) {
    app.Status__c = 'Selected';
}
update appsToSelect;
System.debug('Updated ' + appsToSelect.size() + ' applications to Selected.');
