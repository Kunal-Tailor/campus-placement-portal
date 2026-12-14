# 5-Minute Live Demo Script

1. **0:00 – 0:45 | Login & App Overview**
   - Open Salesforce and switch to **Placement Portal** from the App Launcher.
   - Briefly show the tabs: **Home, Students, Companies, Placement Drives, Applications, Offers, Reports, Dashboards**.
2. **0:45 – 1:45 | Student Record & Eligible Drives LWC**
   - Open an eligible student (e.g., **Aarav Sharma**, CSE, CGPA 9.1, 0 backlogs).
   - Point out the **Eligible Drives** LWC card on the Student Record Page showing matching Open drives.
   - Click **Apply** on an eligible drive → show the success toast and watch the drive disappear from the list and appear in the **Applications** related list.
3. **1:45 – 2:30 | Validation & Duplicate Guard**
   - Open a student with active backlogs (e.g., **Siddharth Rao**) → show the empty state (`"No eligible drives right now"`).
   - Try creating an Application manually for that student → show the Validation Rule error: `"Students with active backlogs are not eligible."`
4. **2:30 – 3:45 | Shortlist, Select & Automated Offer Flow**
   - Open an existing `Applied` or `Interview` Application record.
   - Change **Status** from `Interview` to `Selected` and save.
   - Refresh the **Student** record → show `Placement_Status__c` automatically updated to `Placed` (via Apex Trigger).
   - Open the **Offers** related list → show the newly created `Offer__c` record (`Joining_Date__c` = Today + 60, `Offer_Status__c = Issued`) created by Flow, and mention the congratulatory email sent to the student.
5. **3:45 – 5:00 | Reports & Dashboard**
   - Open the **Placement Overview** dashboard.
   - Walk through the 4 widgets: Applications by Status (Donut), Placed Students by Branch (Bar), Average Package LPA (Metric), and Drive-wise Applicant Count (Table).
