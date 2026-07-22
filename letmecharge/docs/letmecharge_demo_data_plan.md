# LetMeCharge Demo Data Guide (English)

This guide outlines how we generate and manage realistic English demo data for the **LetMeCharge** tenant in our CRM and automation workflow.

We have updated the presentation file [presentation.html](file:///home/herbrand/projects/docs/letmecharge/docs/presentation.html) to incorporate the automated **Address Verification** step, created a PostgreSQL seed script [seed_demo_leads.sql](file:///home/herbrand/projects/docs/letmecharge/docs/seed_demo_leads.sql), and generated a mock offer [maria_offer_lugenergy.html](file:///home/herbrand/projects/docs/letmecharge/docs/maria_offer_lugenergy.html) from Maria.

---

## 1. Demo Data Funnel Overview

The demo data maps to the following pipeline stages and scenarios, showcasing automatic verification, communication, reviews, and dropouts:

| Lead Name | Email (`@letmecharge.enlightened.services`) | Status | Charger Requested | Address | Story & Demo Scenario |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Petro** | `petro@...` | **Proposal Sent** | Wallbox Pulsar Plus | 142 Baker St, London | **Happy Path:** Request -> Address Verified -> Video Received & Approved -> Maria created offer -> Sent. |
| **Sarah** | `sarah@...` | **Awaiting Video** | Easee One | 45 High St, Oxford | **Awaiting Video:** Automated welcome & unique video request upload link sent from `info@letmecharge.enlightened.services`. |
| **Clara** | `clara@...` | **Video Received** | Zaptec Go | 12 Windsor Rd, Manchester | **Video Uploaded:** Lead has replied with a video showing their meter box. Sent to Maria (LugEnergy) for calculations. |
| **Michael** | `michael@...` | **Proposal Created** | Ohme ePod | 88 Queens Rd, Bristol | **Internal Review:** Maria sent the quotation to `intern@letmecharge.enlightened.services`. Draft offer is ready. |
| **John** | `john@...` | **Contacted** | Tesla Wall Connector | 999 Incorrect Lane | **Address Verification Issue:** Invalid address failed automated registry check. Melany called client to correct it. |
| **David** | `david@...` | **Lost** | Pod Point Solo | 33 Park Lane, Leeds | **Dropout (Afhaken):** Received offer but chose a local competitor bundling installation with energy. |

---

## 2. Address Verification Logic (Updated in Presentation)

Address validation is now explicitly highlighted as part of the **New Lead** step (Slide 3 in the presentation):
- **Import Check:** When a lead is imported from partner emails, the system runs an automated registry API check (e.g., Cadastre / Google Maps geocoding).
- **Auto-Correction:** Typographical errors (like a slightly wrong postcode) are auto-corrected.
- **Fail Safe:** If the address is completely unresolvable (e.g., *999 Incorrect Lane*), the automatic video request email is blocked, and the lead is flagged with status `nog_te_contacteren` for manual review by a sales agent.

---

## 3. How to Seed the Demo Data

To load these test leads and their complete conversation/action history (contactmoments) into your system, run the SQL seed script in your terminal using the database connection string:

```bash
psql "$DATABASE_URL" -f /home/herbrand/projects/docs/letmecharge/docs/seed_demo_leads.sql
```

This SQL script is designed to:
1. Automatically look up the tenant ID for `'letmecharge'`.
2. Insert target addresses into `crm.adres`.
3. Create lead organizations in `crm.organisatie` matching the specific stages.
4. Establish contact persistence (`crm.persoon`).
5. Populate communication history log entries (`crm.contactmoment`) showing emails to/from the leads, video submission logs, and internal draft reviews.

---

## 4. Walkthrough Inspection Media (Demo Videos/Images)

These generated walkthrough assets simulate the customer's camera route from their **meter cabinet** to the **installation spot** outside:

````carousel
![1. Meter Cabinet Inspection](/home/herbrand/.gemini/antigravity-cli/brain/ac68b601-bcbe-4cf6-90e5-9b2feedb0338/meter_cabinet_1784717502010.jpg)
<!-- slide -->
![2. Outdoor Cable Routing Pathway](/home/herbrand/.gemini/antigravity-cli/brain/ac68b601-bcbe-4cf6-90e5-9b2feedb0338/cable_route_1784717516286.jpg)
<!-- slide -->
![3. Garage Mounting Wall](/home/herbrand/.gemini/antigravity-cli/brain/ac68b601-bcbe-4cf6-90e5-9b2feedb0338/installation_spot_1784717536213.jpg)
````

---

## 5. Subledger & Accounting Integration Strategy

When dealing with quotations and potential customer dropouts, we apply standard accounting best practices in **Subledger**:

### Should a Quotation (Offerte) be registered in Subledger?
- **No.** A quotation is not a financial obligation or transaction. It must **not** be recorded as an invoice in the Subledger database.
- **Why?** Recording quotations as invoices would artificially inflate your accounts receivable (debiteuren) and revenue forecasts.

### What if the Customer Drops Out (Afhaken)?
- If the customer cancels, the lead status in the CRM is set to **Lost** (`niet_geinteresseerd`). 
- Because the quotation was never recorded in Subledger, **no administrative cleanup or credit notes (creditfacturen) are required**, keeping your accounting records clean and compliant.

### The Correct Billing Flow:
1. **CRM Stage (Offer Sent):** The offer exists only in the CRM as a document/concept.
2. **Acceptance (Deposit Paid):** When the lead approves the quotation (e.g., Petro pays the 50% deposit via the Bunq ES account), **Bancs** detects the transaction.
3. **First Invoice (50% Deposit):** The system automatically generates a **deposit invoice (aanbetalingsfactuur)** in Subledger for 50% (£825) and matches it to the payment.
4. **Second Invoice (50% Final):** After the installer completes the job, the remaining 50% invoice (£825) is generated in Subledger.

### Conversion: Sales Lead vs. Active Customer
- **Sales Lead Phase:** Prior to the 50% deposit, the contact is handled purely as a sales lead. The organization is visible in the `crm.lead_organisaties` view (statuses like `nog_te_contacteren`, `contact_gehad`, `wil_meer_info`, `geinteresseerd`, `wil_beginnen`).
- **Active Customer Transition (Status: `started`):** The moment the 50% payment is matched by Bancs, the lead's status is updated to `started` (which maps to `begonnen` in the database).
- **Follow-up Process:** In accordance with the CRM database rules, the organization is now treated as a customer and is excluded from the `lead_organisaties` view. This triggers the follow-up process: hand-over to the installation planning team and synchronization with the **Werkopdracht App**.

---

## 6. Installer Interaction & Werkopdracht Integration Flow

Once the sales lead transitions into an active customer (50% deposit received), the system initiates the **operational handover** to the installers via the **Werkopdracht App**:

### 1. Job Dispatch (CRM/Planning -> Werkopdracht App)
- **Trigger:** Transition to status `started` (maps to `begonnen` in the database).
- **Action:** The system creates a new work order (`werkopdracht`) on the basis of the offering in the database.
- **Payload sent to Installer:**
  - **Client Contact:** Petro Vasiliev (`petro@letmecharge.enlightened.services`)
  - **Site Address:** 142 Baker Street, London, NW1 6XE (validated coordinates)
  - **Hardware:** Wallbox Pulsar Plus
  - **Declared Cable Distance:** 15 meters (entered during video upload)
  - **Walkthrough Media:** Situation video link (`video_142_baker.mp4`) and cabinet/wall inspection photos.

### 2. Appointment Coordination
- **Action:** The assigned installer coordinates the date with the customer and registers it in the Werkopdracht App.
- **Sync:** The database updates the CRM and the global **Agenda/Planning App** with the scheduled date, triggering an automated confirmation email to the customer.

### 3. Execution & Handover (On-Site Flow)
- **QR Registration:** Installer scans the barcode/QR code on the installed charger to register the serial number.
- **Verification:** Installer verifies the actual cable meters against the declared 15m.
- **Complications / Deviations (Additional Work Approval):**
  - *Scenario:* The cable route requires 20m instead of 15m.
  - *Flow:* The installer inputs "20m" and requests approval for additional materials (£70 extra).
  - *CRM Alert:* Sales receives a task to approve additional costs before the installer completes the installation.
- **Completion Photos:** Installer uploads 3 photos of the completed work:
  1. The mounted charger on the brick wall.
  2. The new circuit breaker in the meter cabinet.
  3. The overall cable route.

### 4. Closeout (Completion -> Final Billing)
- **Action:** Installer marks job as completed.
- **Sync:** CRM status moves to `Installation Process` completed.
- **Subledger Trigger:** Subledger automatically generates the final 50% invoice (£825, plus any approved additional work) and emails it to the customer.

### Exception Handling & Operational Issues
During the installation phase, the system handles the following operational exceptions:

1. **Technical Showstoppers (e.g., Outdated Meter Box):**
   - *Issue:* Installer finds that the client's home electrical system cannot support the new charger without a major grid operator upgrade (e.g., 3-phase grid upgrade required).
   - *Handling:* Installer pauses the work order with status `paused_technical_issue` and uploads photos of the panel. The system alerts CRM, creating an escalation task for the sales team to coordinate with the grid operator.
   - *Prevention:* This risk is partially mitigated during the intake phase by requiring the customer to upload a clear, high-resolution photo of the open meter cabinet alongside their video. This allows Maria/technical desk to detect panel limitations and main fuse restrictions before dispatching the installer.
2. **Customer No-Show:**
   - *Issue:* The installer arrives at the scheduled time, but the customer is not home.
   - *Handling:* The installer flags a "No-Show" event in the app (requiring a geo-tagged photo of the location). The system automatically sends a reschedule link to the customer and flags the lead in CRM for sales rep follow-up.
3. **Additional Work (Meerwerk) Refused:**
   - *Issue:* Installer requests approval for additional cabling, but the client refuses the extra charge.
   - *Handling:* The installation is put on hold. A conflict task is assigned to the sales rep in the CRM to contact the client and negotiate a resolution (e.g., discount or path change).
4. **Defective or Wrong Hardware Delivery:**
   - *Issue:* The charger is dead-on-arrival or the wrong brand was delivered.
   - *Handling:* Installer flags `hardware_issue` in the app. This automatically triggers a warehouse replacement shipping request and prompts a calendar task to reschedule the installation.





