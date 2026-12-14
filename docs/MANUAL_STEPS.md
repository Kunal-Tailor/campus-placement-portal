# Manual UI Steps

Complete these steps in the Salesforce UI after deploying metadata:

1. **Assign Permission Set to Your User**
   - Setup → **Users** → **Permission Sets** → **Placement Admin** → **Manage Assignments** → **Add Assignment** → select your user → **Assign**.
2. **Verify Organization-Wide Defaults (OWDs)**
   - Setup → **Sharing Settings** → **Edit**:
     - Set `Student__c`, `Application__c`, and `Offer__c` to **Private** (if simulating student-level isolation) or **Public Read/Write** for admin-only demo.
     - Keep `Company__c` and `Placement_Drive__c` as **Public Read Only** (or **Public Read/Write**).
3. **Verify Student Record Page Activation**
   - Open any **Student** record inside **Placement Portal** → if **Eligible Drives** is not visible, click Gear Icon → **Edit Page** → **Activation** → **App Default** → **Assign as App Default** → select **Placement Portal** → **Save**.
4. **Add Dashboard to Home Page (Optional for Demo)**
   - Open **Placement Portal** → **Home** tab → Gear Icon → **Edit Page** → drag **Dashboard** component onto the canvas → select **Placement Overview** → **Save** → **Activate** → **Assign as App Default** for **Placement Portal**.
5. **Verify Email Deliverability (For Offer Flow)**
   - Setup → **Deliverability** → set **Access level** to **All email** → **Save**.
