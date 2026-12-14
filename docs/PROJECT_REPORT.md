# Campus Placement & Internship Portal — Project Report

**Platform:** Salesforce Developer Edition (`placementOrg`)  
**GitHub Repository:** https://github.com/Kunal-Tailor/campus-placement-portal  
**Tech Stack:** Salesforce Apex, Lightning Web Components (LWC), Record-Triggered Flow, Validation Rules, Permission Sets, Reports & Dashboards, Salesforce CLI (`sf`)

---

## 1. Abstract
Colleges often manage campus placements and internships using disconnected spreadsheets, leading to eligibility errors, duplicate applications, delayed offer tracking, and zero real-time visibility. The **Campus Placement & Internship Portal** is a cloud-native Salesforce application that centralizes student profiles, recruiting companies, placement drives, applications, and job offers with declarative validation, bulkified Apex triggers, a Lightning Web Component (`eligibleDrives`), Record-Triggered Flow automation, role-based Permission Sets, and executive dashboards.

## 2. Problem Statement
Manual Excel-based placement tracking suffers from:
- No automated enforcement of eligibility criteria (CGPA cutoffs, active backlogs, allowed branches).
- Risk of duplicate student applications to the same drive.
- Manual offer letter tracking and email notifications.
- Lack of role-based access control between placement admins, officers, and students.
- Time-consuming manual aggregation for branch-wise placement statistics.

## 3. Objectives
- Centralize Students, Companies, Placement Drives, Applications, and Offers in a relational Salesforce data model.
- Enforce eligibility and data integrity automatically via Validation Rules and bulkified Apex triggers.
- Provide a one-click **Eligible Drives** LWC on the Student record page (`Student_Record_Page`).
- Automate Offer creation and congratulatory emails upon selection using Salesforce Flow.
- Provide real-time placement analytics via Reports (`Placement Reports`) and Dashboards (`Placement Overview`).

## 4. Scope
The portal covers the end-to-end campus recruitment lifecycle: student onboarding, company & drive setup, automated eligibility filtering, one-click application submission, interview status progression, automated offer issuance, and placement reporting.

## 5. Existing vs. Proposed System
| Aspect | Existing System (Excel) | Proposed System (Salesforce Portal) |
|---|---|---|
| Data Storage | Multiple local spreadsheets | Normalized Salesforce Custom Objects |
| Eligibility Check | Manual filtering | Real-time Apex (`PlacementEligibilityService`) + Validation Rules |
| Duplicate Prevention | Manual lookup | Bulkified `ApplicationTriggerHandler` (DB + intra-batch) |
| Offer & Email | Manual creation & emails | Record-Triggered Flow (`Application_Selected_Create_Offer`) |
| Security | Shared file / no field security | Permission Sets (`Placement_Admin`, `Placement_Officer`, `Student_Viewer`) |
| Analytics | Manual pivot tables | Live Reports & `Placement Overview` Dashboard |

## 6. Tech Stack
- **Platform:** Salesforce Developer Edition (API v62.0 / v68.0)
- **CLI & Source Format:** Salesforce CLI (`@salesforce/cli@2.161.16`), SFDX source format
- **Backend:** Apex (`with sharing`, Trigger Handler pattern, `@AuraEnabled` service), SOQL
- **Frontend:** Lightning Web Components (HTML, JS, CSS, SLDS), Lightning App Builder (`FlexiPage`)
- **Automation & Declarative:** Validation Rules, Roll-Up Summary Fields, Record-Triggered Flow, Permission Sets, Custom Report Type, Reports & Dashboards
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

### Custom Objects Summary
1. `Student__c`: Stores academic profile (`Branch__c`, `CGPA__c`, `Backlogs__c`, `Skills__c`, `Resume_Link__c`, unique `Email__c`, `Placement_Status__c`).
2. `Company__c`: Stores recruiting company profile (`Industry__c`, `Package_LPA__c`, `Min_CGPA__c`, multi-select `Allowed_Branches__c`, `Website__c`).
3. `Placement_Drive__c` (`DRV-{0000}`): Links to `Company__c` via Lookup and tracks `Drive_Date__c`, `Status__c`, `Min_CGPA__c`, and Roll-Up Summary counts (`Applicant_Count__c`, `Selected_Count__c`).
4. `Application__c` (`APP-{0000}`): Junction object with Master-Detail relationships to `Student__c` and `Placement_Drive__c`, tracking `Status__c` and `Applied_On__c`.
5. `Offer__c` (`OFR-{0000}`): Links to `Application__c` via Lookup, storing `Package_LPA__c`, `Joining_Date__c`, and `Offer_Status__c`.

## 8. Features & Implementation
- **Validation Rules (5 Rules):**
  - `Application__c.CGPA_Below_Minimum`: Blocks applications when `Student__r.CGPA__c < Placement_Drive__r.Min_CGPA__c`.
  - `Application__c.Active_Backlogs_Not_Allowed`: Blocks applications when `Student__r.Backlogs__c > 0`.
  - `Application__c.Drive_Not_Accepting_Applications`: Blocks new applications to `Closed` or `Completed` drives.
  - `Student__c.CGPA_Range_Check`: Enforces `0 <= CGPA__c <= 10`.
  - `Offer__c.Joining_Date_Must_Be_Future`: Ensures `Joining_Date__c > TODAY()`.
- **Bulkified Apex (`with sharing`):**
  - `ApplicationTrigger` + `ApplicationTriggerHandler`: Defaults `Applied_On__c` to `Date.today()`, blocks duplicate `(Student__c, Placement_Drive__c)` applications (both against database records and within the same 200-record DML batch), and updates `Student__c.Placement_Status__c` to `Placed` when `Status__c` becomes `Selected`.
  - `OfferTrigger` + `OfferTriggerHandler`: Enforces a single `Accepted` offer per student across both database records and intra-batch DML.
  - `PlacementEligibilityService`: Exposes `@AuraEnabled(cacheable=true) getEligibleDrives(Id studentId)` and `@AuraEnabled applyToDrive(Id studentId, Id driveId)` with `AuraHandledException` error handling.
  - `PlacementAnalyticsController`: Exposes `getPlacementKPIs()`, `getDriveApplicants(Id driveId)`, and `updateApplicationStatus(Id applicationId, String newStatus)` for Home KPIs and Drive applicant management.
- **Lightning Web Components (3 Components):**
  - `eligibleDrives`: Embedded on `Student_Record_Page` for `Placement_Portal`. Uses `@wire` + `refreshApex`, `lightning-datatable` with an **Apply** row button, SLDS styling, loading spinner, empty state (`"No eligible drives right now"`), and toast notifications (plus Jest unit tests in `eligibleDrives.test.js`).
  - `placementKpiSummary`: Embedded on `Placement_Portal_Home` showing live **Placement Rate %**, **Open Drives**, **Offers Issued**, and **Average & Highest Package (LPA)**.
  - `driveApplicants`: Embedded on `Placement_Drive_Record_Page` showing drive applicants with one-click **Shortlist**, **Interview**, **Select (Issue Offer)**, and **Reject** row actions.
- **Record-Triggered Flow (`Application_Selected_Create_Offer`):**
  - Triggers when `Application__c.Status__c` changes to `Selected`.
  - Creates an `Offer__c` record (`Package_LPA__c` from Company, `Joining_Date__c = TODAY() + 60`, `Offer_Status__c = Issued`).
  - Checks if `Student__r.Email__c` is present and sends a congratulatory email via `emailSimple` (with a fault path so bulk transactions never roll back on email limits).
- **Analytics:**
  - Custom Report Type `Applications_with_Details`, 4 reports in `Placement Reports` (`Applications_by_Status`, `Placed_Students_by_Branch`, `Offers_by_Company`, `Drive_wise_Applicant_Count`), and the `Placement Overview` Dashboard.

## 9. Security Model
Implemented modularly using Permission Sets:
- `Placement_Admin`: Full CRUD + Modify All / View All on all 5 objects, app/tab visibility, and Apex class access.
- `Placement_Officer`: Create, Read, Edit on all 5 objects; Delete on `Application__c`.
- `Student_Viewer`: Read on `Company__c`, `Placement_Drive__c`, and `Offer__c`; Read/Edit on `Student__c` and Read/Create/Edit on `Application__c`.

## 10. Testing and Results

### Apex Unit Tests (`sf apex run test --code-coverage`)
- **Test Run Outcome:** **Passed (8/8 tests, 100% pass rate)**
- **Org Wide Code Coverage:** **90%**
  - `ApplicationTrigger`: **100%**
  - `OfferTrigger`: **100%**
  - `OfferTriggerHandler`: **95%**
  - `PlacementEligibilityService`: **92%**
  - `ApplicationTriggerHandler`: **89%**
  - `PlacementAnalyticsController`: **84%**
- **Scenarios Covered:** Positive insert & defaults, duplicate application prevention (DB + intra-batch), single accepted offer enforcement (DB + intra-batch), 200-record bulk `Selected` status update, eligibility filtering, Home KPI aggregation, Drive applicant status updates, and `AuraHandledException` handling.
- **LWC Jest Tests:** Added `eligibleDrives.test.js` covering datatable rendering, empty state, and `applyToDrive` row action.

### End-to-End Sample Data & Smoke Test (`placementOrg`)
- **Imported Sample Data:** `Company__c` (5), `Placement_Drive__c` (6), `Student__c` (15), `Application__c` (12), `Offer__c` (2 auto-created by Flow).
- **Smoke Test (`scripts/apex/smoke_test.apex`) Verified:**
  - Ineligible student (active backlogs) blocked by `Active_Backlogs_Not_Allowed`.
  - Duplicate application blocked by `ApplicationTriggerHandler`.
  - Updating 2 `Interview` applications to `Selected` created 2 `Offer__c` records and marked 2 `Student__c` records as `Placed`.

## 11. Challenges and Solutions
- **Multi-select Picklist Filtering:** `Allowed_Branches__c` stores semicolon-separated values; solved cleanly in Apex by splitting on `;` into a `Set<String>`.
- **Junction Object Report Type:** Standard `CustomEntity$Application__c` is obsolete when an object has two Master-Detail parents; solved by creating the `Applications_with_Details` Custom Report Type.
- **Bulk Email Limits in Flow:** Sending 200 emails in one bulk test transaction exceeds synchronous email limits; solved by adding a `faultConnector` (`Handle_Email_Fault`) on `Send_Congratulations_Email` so `Offer__c` creation and `Student__c` placement updates succeed reliably at scale.

## 12. Conclusion
The Campus Placement & Internship Portal demonstrates how declarative Salesforce features combined with bulkified Apex and modern LWC deliver a scalable, secure, and user-friendly placement management solution.

## 13. Future Scope
- Experience Cloud student self-service portal.
- Resume parsing and skill-based drive recommendations.
- Calendar integration for interview scheduling.

## 14. Screenshots
Attach screenshots captured per `docs/SCREENSHOT_CHECKLIST.md`:
1. Placement Portal Lightning App (`01_placement_portal_app.png`)
2. Schema Builder (`02_schema_builder.png`)
3. Student Record Page with `eligibleDrives` LWC (`03_student_eligible_drives_lwc.png`)
4. Offer Flow & Auto-Generated Offer (`06_offer_flow_builder.png`, `07_offer_record_created.png`)
5. Placement Overview Dashboard (`08_placement_overview_dashboard.png`)
6. Apex Test Coverage Terminal Output (`09_apex_test_coverage.png`)

## 15. References
- Salesforce Apex Developer Guide
- Salesforce Lightning Web Components Developer Guide
- Salesforce Flow Builder Documentation
