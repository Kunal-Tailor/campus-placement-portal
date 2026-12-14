# Campus Placement & Internship Portal — 10-Slide Presentation Outline

1. **Title Slide**
   - Campus Placement & Internship Portal on Salesforce
   - Mini-Project Evaluation | Built with Apex, LWC, Flow & Declarative Tools
2. **Problem Statement**
   - Limitations of Excel-based placement tracking
   - Manual eligibility errors, duplicate applications, delayed offer updates
3. **Objectives & Proposed Solution**
   - Centralized Salesforce app (`Placement Portal`)
   - Automated eligibility, duplicate prevention, offer generation, and analytics
4. **System Architecture & Tech Stack**
   - Salesforce Developer Edition (API v62.0+)
   - 5 Custom Objects, Validation Rules, Apex (`with sharing`), LWC, Flow, Permission Sets
5. **Data Model & Relationships**
   - ER Diagram: `Company__c`, `Placement_Drive__c`, `Student__c`, `Application__c`, `Offer__c`
   - Master-Detail vs Lookup choices & Roll-Up Summary fields
6. **Eligibility & Data Integrity**
   - 5 Validation Rules (CGPA range, min CGPA, zero backlogs, open drive, future joining date)
   - Bulkified `ApplicationTriggerHandler` for duplicate prevention
7. **Lightning Web Component: `eligibleDrives`**
   - Embedded on `Student__c` Record Page
   - `@wire` + `refreshApex`, SLDS `lightning-datatable`, one-click Apply & Toast feedback
8. **Automation: Offer Creation Flow**
   - Record-Triggered Flow `Application_Selected_Create_Offer`
   - Creates `Offer__c` (+60 days joining date) & sends congratulatory email
9. **Security & Analytics**
   - 3 Permission Sets (`Placement_Admin`, `Placement_Officer`, `Student_Viewer`)
   - 4 Summary Reports & `Placement Overview` Dashboard
10. **Testing, Demo & Future Scope**
    - Positive, negative & 200-record bulk Apex tests (>= 85% coverage)
    - Live demo highlights & future Experience Cloud roadmap
