# LetMeCharge CRM Implementation Plan (Gefaseerd Stappenplan)

Dit document bevat het volledige plan voor de aanpassing van ons CRM en de integratie met onze Enlightened apps voor **LetMeCharge**.

---

## 1. Funnel & Statussen (Engelstalig)

| Status | Omschrijving / Trigger |
|---|---|
| **1. New Lead** | Automatische CRM-import vanuit partner e-mail. Verdeeld over team (Alona 50%, Uliana 20%, Elena 20%, Melany 10%). |
| **2. Contacted** | Eerste telefoongesprek gevoerd door sales rep. |
| **3. Awaiting Video** | Automatische mail verzonden met unieke link voor upload van de situatievideo. |
| **4. Video Reminder** | Na 48 uur geen video: automatische herinneringsmail. Na 96 uur: taak voor nabeltje. |
| **5. Video Received** | Video geüpload. Notificatie naar Maria (LugEnergy) voor technische berekening. |
| **6. Proposal Sent** | 10% marge toegevoegd. Offerte-mail klaargezet als concept (*Draft*) in Mail Concepts. |
| **7. Installation Scheduled** | Datum ingevoerd. 50% deposit factuur gegenereerd. |
| **8. Installation Completed** | 50% slotbetaling gematcht via Bancs. Automatische review-enquête verzonden. |
| **9. Lost** | Klant afgehaakt of geannuleerd. |

---

## 2. Drie-Fasen Roadmap

### Fase 1: Proof of Concept (PoC – Target: 24 Juli)
- **CRM Lead Pipeline**: Engelstalige UI en statussen.
- **Video Upload Link**: Automatische e-mail met unieke uploadlink voor situatievideo.
- **Mail Concepts**: Offerte- en herinnerings-emails worden als concept (*Draft*) klaargezet voor handmatige controle door Alona/Uliana.

### Fase 2: Financiële Automatisering
- **Bancs**: Real-time Bunq/SEPA banktransactie sync. Automatisch matchen van de 50% deposit en 50% slotbetaling op het factuurnummer.
- **Accountancy**: Automatische PDF-factuur- en BTW-generatie.

### Fase 3: Veldwerk, Portals & AI Assistance
- **Werkopdracht App**: Digitale werkbonnen voor monteurs op locatie inclusief foto-oplevering & QR-code stickers op installaties.
- **Customer & Mobile Installer Portal**: Portals voor klanten en monteurs.
- **AI Assist**: AI-scan van meterkastfoto's en wekelijkse concept opvolgmails.
