# LetMeCharge CRM Implementation Plan

This document contains the complete plan for customizing our CRM and integrating it with our Enlightened apps for **LetMeCharge**.

---

## 1. Funnel & Statuses

| Status | Description / Trigger |
|---|---|
| **1. New Lead** | Automatic CRM import from partner email. Distributed across team (Alona 50%, Uliana 20%, Elena 20%, Melany 10%). |
| **2. Contacted** | First phone call completed and situation video requested by sales rep. |
| **3. Awaiting Video** | System awaits video. Automatic email sent with unique upload link. |
| **4. Video Reminder** | No video after 48 hours: automatic reminder email. After 96 hours: task for follow-up call. |
| **5. Video Received** | Video uploaded. Notification to Maria (LugEnergy) for technical calculation. |
| **6. Proposal Created** | Maria prepares the quotation/calculation and sends it to the system. |
| **7. Proposal Sent** | System adds 10% margin, sends the quotation, and requests the 50% deposit. |
| **8. Deposit Received** | 50% deposit matched via Bancs. If unpaid after 2 weeks: automatic reminder email. If unpaid after 4 weeks: automatic CRM task for sales rep to call client. |
| **9. Installation Process** | Project handed over to installation team (installers / Werkopdracht App). Scheduling, execution, completion photos, and final payment matching are managed under this separate process. |
| **10. Lost** | Customer dropped out or cancelled (prior to deposit). |

---

## 2. Planning & Alignment
 
### 🏁 Proof of Concept (PoC – Target: July 31)
- **CRM Lead Pipeline**: English UI and statuses.
- **Video Upload Link**: Automatic email with unique upload link for situation video.
- **Mail Concepts**: Quotations are sent automatically as soon as Maria submits the calculation/quotation to the system. Reminder emails are saved as drafts or sent directly.
 
### 🛠️ Technology Stack Choice
- **Frontend & Backend**: **SvelteKit (JavaScript)** - chosen as the most agile environment for rapid AI integration, API development, and UI responsiveness.
- **Database**: **PostgreSQL** - chosen for robust transactional storage, vector/JSON capabilities for AI models, and structured schema migration management.

### 🔄 Progress & Feedback Rhythm
- **Status Meetings**: We schedule a progress and feedback session **2 times per week**.
- **Objective**: Discuss current status, demonstrate intermediate deliveries, and address bottlenecks.

---

## 3. Future Considerations & Safety Guidelines

### 🛡️ Version Control & Deployments
- **Zero-Downtime Operations**: Testing and acceptance procedures must be designed to never interrupt daily operations.
- **Rollback Strategy**: Robust version control and staging environments to allow immediate rollbacks in case of unexpected bugs.

### 💾 Schema & Database Changes
- **High-Precaution Migrations**: UI adjustments and database extensions are simple, but database schema modifications (renaming/deleting fields) require maximum caution, strict migrations, and backup plans to avoid locking systems.
- **AI Adaptability**: Future AI modules (e.g., metercab image scans, automated templates) will be integrated through modular APIs to preserve core system integrity.
