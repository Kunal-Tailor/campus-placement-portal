/**
 * @description Handler for OfferTrigger.
 *              Enforces that a Student can have at most one Accepted Offer__c at a time.
 */
public with sharing class OfferTriggerHandler {

    /**
     * @description Blocks inserting or updating an Offer__c to Accepted if the student
     *              already has another Accepted offer in the database or in the same batch.
     * @param newOffers List of Offer__c records in Trigger.new.
     * @param oldMap    Map of prior Offer__c records (null on insert).
     */
    public static void handleBeforeInsertOrUpdate(List<Offer__c> newOffers, Map<Id, Offer__c> oldMap) {
        List<Offer__c> acceptedOffers = new List<Offer__c>();
        Set<Id> applicationIds = new Set<Id>();
        Set<Id> currentOfferIds = new Set<Id>();

        for (Offer__c ofr : newOffers) {
            Boolean becomingAccepted = ofr.Offer_Status__c == 'Accepted'
                && (oldMap == null || oldMap.get(ofr.Id).Offer_Status__c != 'Accepted');
            if (becomingAccepted && ofr.Application__c != null) {
                acceptedOffers.add(ofr);
                applicationIds.add(ofr.Application__c);
                if (ofr.Id != null) {
                    currentOfferIds.add(ofr.Id);
                }
            }
        }

        if (acceptedOffers.isEmpty()) {
            return;
        }

        // Map Application__c -> Student__c
        Map<Id, Id> appToStudent = new Map<Id, Id>();
        for (Application__c app : [
            SELECT Id, Student__c
            FROM Application__c
            WHERE Id IN :applicationIds
        ]) {
            appToStudent.put(app.Id, app.Student__c);
        }

        Set<Id> studentIds = new Set<Id>(appToStudent.values());
        if (studentIds.isEmpty()) {
            return;
        }

        // Find students who already have an Accepted offer in the database
        Set<Id> studentsWithAcceptedOffer = new Set<Id>();
        for (Offer__c existing : [
            SELECT Id, Application__r.Student__c
            FROM Offer__c
            WHERE Offer_Status__c = 'Accepted'
            AND Application__r.Student__c IN :studentIds
            AND Id NOT IN :currentOfferIds
        ]) {
            if (existing.Application__r != null && existing.Application__r.Student__c != null) {
                studentsWithAcceptedOffer.add(existing.Application__r.Student__c);
            }
        }

        // Enforce single accepted offer across DB and intra-batch
        Set<Id> batchAcceptedStudents = new Set<Id>();
        for (Offer__c ofr : acceptedOffers) {
            Id studentId = appToStudent.get(ofr.Application__c);
            if (studentId == null) {
                continue;
            }
            if (studentsWithAcceptedOffer.contains(studentId) || batchAcceptedStudents.contains(studentId)) {
                ofr.addError('This student has already accepted an offer.');
            } else {
                batchAcceptedStudents.add(studentId);
            }
        }
    }
}
