# Viva Q&A (30 Questions & Answers)

1. **What are the 5 custom objects in this project?**  
   `Student__c`, `Company__c`, `Placement_Drive__c`, `Application__c`, and `Offer__c`.
2. **Why is `Application__c` a junction object?**  
   It models a many-to-many relationship between `Student__c` and `Placement_Drive__c` using two Master-Detail relationships.
3. **What is the difference between Master-Detail and Lookup relationships?**  
   Master-Detail enforces parent ownership, cascade delete, and supports Roll-Up Summary fields; Lookup is loosely coupled without roll-up summaries.
4. **Why did you use Master-Detail between `Placement_Drive__c` and `Application__c`?**  
   So `Placement_Drive__c` can use Roll-Up Summary fields (`Applicant_Count__c` and `Selected_Count__c`).
5. **Why is `Company__c` a Lookup on `Placement_Drive__c`?**  
   Drives reference a company without requiring cascade deletion or roll-up summaries on `Company__c`.
6. **What is a Roll-Up Summary field?**  
   A read-only field on a master object that aggregates child detail records (COUNT, SUM, MIN, MAX), such as `Selected_Count__c` filtered by `Status__c = Selected`.
7. **What are Validation Rules and when do they execute?**  
   Declarative rules that evaluate formulas before a record is saved to the database and block invalid DML with an error message.
8. **How did you prevent `Drive_Not_Accepting_Applications` from blocking status updates on existing applications?**  
   By scoping the formula with `(ISNEW() || ISCHANGED(Placement_Drive__c))`.
9. **What is the One-Trigger-Per-Object pattern?**  
   Keeping a single trigger (`ApplicationTrigger`) per object and delegating logic to a handler class (`ApplicationTriggerHandler`) for predictable execution order and maintainability.
10. **What does `with sharing` do in Apex?**  
    It enforces the running user's record-level sharing rules rather than running in system context.
11. **What are Salesforce Governor Limits?**  
    Runtime limits in a multi-tenant environment (e.g., max 100 SOQL queries and 150 DML statements per synchronous transaction).
12. **How is `ApplicationTriggerHandler` bulkified?**  
    It collects IDs in sets/maps, performs a single SOQL query outside loops, and executes a single DML update outside loops.
13. **How do you prevent duplicate applications within the same insert batch?**  
    By maintaining a `Set<String>` of `StudentId-DriveId` composite keys seen in `Trigger.new` alongside existing DB keys.
14. **When should you use Apex Trigger vs. Flow?**  
    Use Flow for declarative automation like creating an Offer and sending an email; use Apex for complex cross-record/intra-batch duplicate checks and custom LWC backend logic.
15. **What is `@AuraEnabled(cacheable=true)`?**  
    Exposes an Apex method to LWC for `@wire` read operations with client-side Lightning Data Service caching.
16. **How do you refresh cached `@wire` data after an imperative Apex call?**  
    By calling `refreshApex(this.wiredDrivesResult)` from `@salesforce/apex`.
17. **What is the difference between `@wire` and imperative Apex calls in LWC?**  
    `@wire` is reactive and ideal for reading data automatically; imperative calls are triggered explicitly (e.g., clicking "Apply") and are required for DML.
18. **What is `recordId` in an LWC?**  
    A public `@api recordId` property automatically populated by Lightning Record Pages with the current record's ID.
19. **How is `Allowed_Branches__c` (Multi-Select Picklist) checked in Apex?**  
    By splitting the semicolon-delimited string (`allowedBranches.split(';')`) into a `Set<String>` and checking `contains(student.Branch__c)`.
20. **What is `AuraHandledException`?**  
    An Apex exception that surfaces clean, user-friendly error messages to Lightning Web Components.
21. **What LWC lifecycle hooks exist?**  
    `constructor()`, `connectedCallback()`, `renderedCallback()`, `disconnectedCallback()`, and `errorCallback()`.
22. **How do you show toast notifications in LWC?**  
    By importing and dispatching `ShowToastEvent` from `lightning/platformShowToastEvent`.
23. **What is SLDS?**  
    Salesforce Lightning Design System — the CSS framework providing standard Lightning styling (`slds-p-horizontal_medium`, `slds-notify`, etc.).
24. **What is a Record-Triggered Flow?**  
    A declarative automation that runs automatically when a record is created, updated, or deleted.
25. **Why did we add a Decision element before `emailSimple` in the Flow?**  
    To verify `$Record.Student__r.Email__c` is not null so the email action never fails on records missing an email.
26. **Why use Permission Sets instead of Profiles?**  
    Permission Sets are modular, additive, and much easier to deploy and assign in SFDX projects.
27. **What is the difference between `Modify All` and `Create/Read/Edit/Delete`?**  
    `Modify All` bypasses sharing rules and grants full access to every record of that object regardless of ownership.
28. **Why do we write a `TestDataFactory` class?**  
    To centralize reusable test record creation (`@isTest`) and keep test classes clean and maintainable.
29. **What is `Test.startTest()` and `Test.stopTest()` used for?**  
    They reset governor limits for the code block under test and ensure asynchronous processes complete before assertions.
30. **What minimum code coverage is required to deploy Apex to Production?**  
    75% overall Apex code coverage (this project targets >= 85%).
