# Campus Placement & Internship Portal

A centralized Salesforce application built on Salesforce Developer Edition to replace manual Excel-based campus placement tracking with automated eligibility checks, duplicate prevention, offer generation, role-based security, and real-time analytics.

## Architecture Overview

- **Data Model (5 Custom Objects):** `Student__c`, `Company__c`, `Placement_Drive__c`, `Application__c`, `Offer__c`
- **Validation Rules:** Enforces CGPA range (0–10), minimum drive CGPA, zero active backlogs, open drive status, and future offer joining dates.
- **Apex (`with sharing`, bulkified):**
  - `ApplicationTrigger` + `ApplicationTriggerHandler`: Prevents duplicate applications (including intra-batch), defaults `Applied_On__c`, and marks `Student__c.Placement_Status__c = 'Placed'` when an application is `Selected`.
  - `PlacementEligibilityService`: `@AuraEnabled` service returning eligible `Open` drives for a student and handling one-click `applyToDrive`.
- **Lightning Web Component (`c-eligible-drives`):** Embedded on `Student__c` Record Page (`Student_Record_Page`) using `@wire` + `refreshApex`, `lightning-datatable`, SLDS styling, loading spinner, empty state, and toast notifications.
- **Automation (Record-Triggered Flow):** `Application_Selected_Create_Offer` automatically creates an `Offer__c` record (`Joining_Date__c = TODAY() + 60`) and sends a congratulatory email when `Application__c.Status__c` changes to `Selected`.
- **Security:** Permission Sets `Placement_Admin`, `Placement_Officer`, and `Student_Viewer`.
- **Analytics:** `Placement Reports` folder (4 summary reports) and `Placement Overview` dashboard.

## Setup & Deployment

1. **Authenticate to your Developer Edition org:**
   ```bash
   sf org login web --alias placementOrg --set-default
   ```
2. **Deploy metadata:**
   ```bash
   sf project deploy start --target-org placementOrg
   ```
3. **Run Apex unit tests (target >= 85% coverage):**
   ```bash
   sf apex run test --code-coverage --result-format human --wait 10 --target-org placementOrg
   ```
4. **Assign Permission Set:**
   ```bash
   sf org assign permset --name Placement_Admin --target-org placementOrg
   ```
5. **Import sample data:**
   ```bash
   sf data import tree --plan data/plan.json --target-org placementOrg
   sf apex run --file scripts/apex/seed_select_offers.apex --target-org placementOrg
   ```
6. **Open the app:**
   ```bash
   sf org open --target-org placementOrg
   ```

## Screenshots

- *Placeholder: `docs/screenshots/01_placement_portal_app.png` — Placement Portal Lightning App*
- *Placeholder: `docs/screenshots/02_eligible_drives_lwc.png` — Student Record Page with Eligible Drives LWC*
- *Placeholder: `docs/screenshots/03_offer_flow.png` — Application Selected Create Offer Flow*
- *Placeholder: `docs/screenshots/04_placement_dashboard.png` — Placement Overview Dashboard*

## Documentation

- [Project Report](docs/PROJECT_REPORT.md)
- [Presentation Outline (10 Slides)](docs/PPT_OUTLINE.md)
- [5-Minute Demo Script](docs/DEMO_SCRIPT.md)
- [Viva Q&A (30 Questions)](docs/VIVA_QA.md)
- [Manual UI Steps](docs/MANUAL_STEPS.md)
- [Screenshot Checklist](docs/SCREENSHOT_CHECKLIST.md)
