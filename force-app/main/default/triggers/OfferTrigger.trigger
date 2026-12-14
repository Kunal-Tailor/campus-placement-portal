/**
 * @description Trigger on Offer__c delegating all logic to OfferTriggerHandler.
 */
trigger OfferTrigger on Offer__c (before insert, before update) {
    if (Trigger.isBefore) {
        if (Trigger.isInsert) {
            OfferTriggerHandler.handleBeforeInsertOrUpdate(Trigger.new, null);
        } else if (Trigger.isUpdate) {
            OfferTriggerHandler.handleBeforeInsertOrUpdate(Trigger.new, Trigger.oldMap);
        }
    }
}
