/**
 * @description Trigger on Application__c delegating all logic to ApplicationTriggerHandler.
 *              Follows the one-trigger-per-object pattern.
 */
trigger ApplicationTrigger on Application__c (before insert, before update, after update) {
    if (Trigger.isBefore) {
        if (Trigger.isInsert) {
            ApplicationTriggerHandler.handleBeforeInsert(Trigger.new);
        } else if (Trigger.isUpdate) {
            ApplicationTriggerHandler.handleBeforeUpdate(Trigger.new, Trigger.oldMap);
        }
    } else if (Trigger.isAfter) {
        if (Trigger.isUpdate) {
            ApplicationTriggerHandler.handleAfterUpdate(Trigger.new, Trigger.oldMap);
        }
    }
}
