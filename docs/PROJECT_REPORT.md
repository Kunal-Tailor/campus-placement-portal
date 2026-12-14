# Campus Placement & Internship Portal — Project Report

## 1. Abstract
Colleges often manage campus placements and internships using disconnected spreadsheets, leading to eligibility errors, duplicate applications, delayed offer tracking, and zero real-time visibility. The **Campus Placement & Internship Portal** is a cloud-native Salesforce application that centralizes student profiles, recruiting companies, placement drives, applications, and job offers with declarative validation, bulkified Apex triggers, a Lightning Web Component (LWC), Record-Triggered Flow automation, role-based Permission Sets, and executive dashboards.

## 2. Problem Statement
Manual Excel-based placement tracking suffers from:
- No automated enforcement of eligibility criteria (CGPA cutoffs, active backlogs, allowed branches).
- Risk of duplicate student applications to the same drive.
- Manual offer letter tracking and email notifications.
- Lack of role-based access control between placement admins, officers, and students.
- Time-consuming manual aggregation for branch-wise placement statistics.

## 3. Objectives
- Centralize Students, Companies, Placement Drives, Applications, and Offers in a relational data model.
- Enforce eligibility and data integrity automatically via Validation Rules and Apex triggers.
- Provide a one-click **Eligible Drives** LWC on the Student record page.
- Automate Offer creation and congratulatory emails upon selection using Salesforce Flow.
- Provide real-time placement analytics via Reports and Dashboards.

## 4. Scope
The portal covers the end-to-end campus recruitment lifecycle: student onboarding, company & drive setup, eligibility filtering, application submission, interview status progression, automated offer issuance, and placement reporting.

## 5. Existing vs. Proposed System
| Aspect | Existing System (Excel) | Proposed System (Salesforce Portal) |
|---|---|---|
| Data Storage | Multiple local spreadsheets | Normalized Salesforce Custom Objects |
| Eligibility Check | Manual filtering | Real-time Apex + Validation Rules |
| Duplicate Prevention | Manual lookup | Bulkified `ApplicationTriggerHandler` |
| Offer & Email | Manual creation & emails | Record-Triggered Flow (`Application_Selected_Create_Offer`) |
| Security | Shared file / no field security | Permission Sets (`Placement_Admin`, `Placement_Officer`, `Student_Viewer`) |
| Analytics | Manual pivot tables | Live Reports & `Placement Overview` Dashboard |

## 6. Tech Stack
- **Platform:** Salesforce Developer Edition (API v62.0+)
- **CLI & Source Format:** Salesforce CLI (`sf`), SFDX source format
- **Backend:** Apex (`with sharing`, Trigger Handler pattern, `@AuraEnabled` service), SOQL
- **Frontend:** Lightning Web Components (HTML, JS, CSS, SLDS), Lightning App Builder
- **Automation & Declarative:** Validation Rules, Roll-Up Summary Fields, Record-Triggered Flow, Permission Sets, Reports & Dashboards
- **Version Control:** Git / GitHub

## 7. Data Model

```mermaid
erDiagram
    COMPANY__C ||--o{ PLACEMENT_DRIVE__C : "hosts"
    PLACEMENT_DRIVE__C ||--o{ APPLICATION__C : "receives (Master-Detail)"
    STUDENT__C ||--o{ APPLICATION__C : "submits (Master-Detail)"
    APPLICATION__C ||--o{ OFFER__C : "results in"

    STUDENT__C {
        string Name
        email Email__c
        picklist Branch__c
        number CGPA__c
        number Backlogs__c
        picklist Placement_Status__c
    }
    COMPANY__C {
        string Name
        picklist Industry__c
        number Package_LPA__c
        number Min_CGPA__c
        multipicklist Allowed_Branches__c
    }
    PLACEMENT_DRIVE__C {
        autonumber Name
        lookup Company__c
        date Drive_Date__c
        picklist Status__c
        number Min_CGPA__c
        rollup Applicant_Count__c
        rollup Selected_Count__c
    }
    APPLICATION__C {
        autonumber Name
        masterdetail Student__c
        masterdetail Placement_Drive__c
        picklist Status__c
        date Applied_On__c
    }
    OFFER__C {
        autonumber Name
        lookup Application__c
        number Package_LPA__c
        date Joining_Date__c
        picklist Offer_Status__c
    }
```

## 8. Features
- **One-Click Eligible Drives LWC:** Dynamically filters `Open` drives by CGPA, zero backlogs, allowed branches, and prior applications.
- **Automated Duplicate & Eligibility Guards:** Blocks ineligible or duplicate applications at both UI and database levels.
- **Auto-Placement & Offer Issuance:** Updating an Application to `Selected` marks the Student as `Placed`, creates an `Offer__c`, and emails the student.
- **Roll-Up Summaries:** `Placement_Drive__c` tracks `Applicant_Count__c` and `Selected_Count__c` automatically.

## 9. Security Model
- `Placement_Admin`: Full CRUD + Modify All on all 5 objects.
- `Placement_Officer`: Create, Read, Edit on all 5 objects; Delete on `Application__c`.
- `Student_Viewer`: Read on `Company__c`, `Placement_Drive__c`, `Offer__c`; Read/Edit on `Student__c` and `Application__c`.

## 10. Testing and Results
Unit tests in `ApplicationTriggerHandlerTest` and `PlacementEligibilityServiceTest` (using `TestDataFactory`) validate positive, negative, and 200-record bulk scenarios. *(Run `sf apex run test` in Phase 9 to record exact org coverage metrics.)*

## 11. Challenges and Solutions
- **Multi-select Picklist Filtering:** `Allowed_Branches__c` stores semicolon-separated values; solved cleanly in Apex by splitting on `;` into a `Set<String>`.
- **Intra-Batch Duplicates:** Solved in `ApplicationTriggerHandler` by tracking composite `StudentId-DriveId` keys in both existing DB records and the current `Trigger.new` batch.
- **Closed Drive Updates:** Scoped `Drive_Not_Accepting_Applications` validation rule to `ISNEW() || ISCHANGED(Placement_Drive__c)` so existing applications can still be progressed after a drive closes.

## 12. Conclusion
The Campus Placement & Internship Portal demonstrates how declarative Salesforce features combined with bulkified Apex and modern LWC deliver a scalable, secure, and user-friendly placement management solution.

## 13. Future Scope
- Experience Cloud student self-service portal.
- Resume parsing and skill-based drive recommendations.
- Calendar integration for interview scheduling.

## 14. References
- Salesforce Apex Developer Guide
- Salesforce Lightning Web Components Developer Guide
- Salesforce Flow Builder Documentation
