# Master Services Agreement — Extract
## Meridian Healthcare Systems

**Document Type:** Contract (Service Level and Remedies Extract)
**Customer:** Meridian Healthcare Systems (CUST-001)
**Agreement Reference:** MSA-2023-0417-MHS
**Effective Date:** April 1, 2023
**Expiry Date:** March 31, 2025
**Customer Tier:** PLATINUM
**Governing Law:** State of Delaware, United States
**Regulatory Context:** HIPAA Business Associate Agreement in force (BAA-2023-0417-MHS)

> **Note:** This is an extract covering service levels, remedies, compliance obligations, and termination
> provisions. It is not the complete agreement. Sections not relevant to service delivery and account
> management have been omitted.

---

## Schedule A — Subscribed Services

| Product | Licensed Seats | Monthly Fee |
|---------|----------------|-------------|
| DataFlow Platform | 500 | $45,000 |
| InsightIQ Analytics | 300 | $37,200 |
| CloudSync Enterprise | 200 | $85,000 |
| **Total** | | **$167,200** |

Annual Recurring Revenue: **$1,850,000** (inclusive of contracted annual adjustments).

---

## Schedule B — Service Level Commitments

### B.1 Availability

Provider commits to a monthly availability of **99.95%** for each Subscribed Service, measured per calendar
month, excluding Scheduled Maintenance as defined in Section B.5.

99.95% availability permits approximately **21.9 minutes** of unplanned unavailability per 30-day month.

### B.2 Incident Response

| Severity | Definition | Response Target | Update Cadence |
|----------|------------|-----------------|----------------|
| P1 | Complete loss of service or data integrity failure affecting production | **15 minutes** | Every 60 minutes |
| P2 | Material degradation or partial loss of function | **60 minutes** | Every 4 hours |
| P3 | Minor degradation with workaround available | 8 business hours | Daily |
| P4 | Enquiry, feature request, or cosmetic defect | 2 business days | As required |

Response time is measured from the earlier of (a) Provider's automated detection, or (b) Customer's
submission of a support request.

### B.3 Data Replication

For CloudSync Enterprise, Provider commits to a replication lag not exceeding **15 minutes** between
primary and designated replica regions under normal operating conditions.

### B.4 Data Residency

Provider shall maintain all Customer Data, including all replicas, backups, and derived data, within the
geographic regions designated in Schedule D. Provider shall not transfer Customer Data outside designated
regions without prior written authorisation from Customer.

### B.5 Scheduled Maintenance

Provider may perform Scheduled Maintenance with a minimum of **48 hours** advance written notice. Scheduled
Maintenance is excluded from availability calculations under Section B.1.

Provider shall ensure that data submitted during Scheduled Maintenance is buffered and processed following
completion, without loss.

---

## Schedule C — Service Credits

### C.1 Availability Credits

Where monthly availability falls below the commitment in Section B.1, Customer is entitled to service
credits calculated as a percentage of the monthly fee for the affected Service:

| Monthly Availability | Credit |
|----------------------|--------|
| 99.90% – 99.949% | 5% |
| 99.50% – 99.899% | 10% |
| 99.00% – 99.499% | 20% |
| Below 99.00% | 30% |

### C.2 Response Time Credits

Where Provider fails to meet the P1 response target in Section B.2 on more than two occasions in a calendar
month, Customer is entitled to an additional credit of 5% of the monthly fee for the affected Service.

### C.3 Credit Cap

Total credits in any calendar month shall not exceed **30%** of the monthly fee for the affected Service.

### C.4 Credits as Sole Remedy for Availability

Service credits under this Schedule are Customer's sole and exclusive financial remedy for failure to meet
the availability and response commitments in Schedule B, save for Customer's rights under Section E.

> **Account management note:** Schedule C provides remedies calculated against availability and response
> time only. There is no credit mechanism for data loss, data corruption, replication lag, or data residency
> violation. This gap has been raised internally following the TerraForge data loss event
> (INC-2024-1203) and has been referred to Legal and Product for review. Meridian has not yet raised it,
> but a customer in Meridian's position could reasonably observe that the January 8 outage
> (INC-2025-0108) produced a $15,000 credit against an event that forced three hospital facilities onto
> manual paper intake.

---

## Schedule D — Data Residency Designation

Customer Data shall be maintained exclusively within the following regions:

- **Primary:** US-East (Virginia)
- **Designated Replica:** US-West (Oregon)

No transfer outside the United States is authorised under any circumstance, including failover, disaster
recovery, backup, or capacity management.

Provider acknowledges that Customer Data includes Protected Health Information subject to HIPAA and that
continuity of the designated replica is a control relied upon by Customer for compliance purposes.

> **Account management note:** CASE-003 concerns replication lag averaging 5h 12m against the 15-minute
> commitment in Section B.3, sustained from February 11 to March 16, 2025. Meridian's compliance officer has
> assessed this as a potential failure to maintain adequate continuity controls for PHI. Schedule C provides
> no credit remedy for replication lag. Meridian's remedy, if pursued, would be under Section E.2.

---

## Schedule E — Term and Termination

### E.1 Term

Initial term of twenty-four (24) months from the Effective Date, expiring March 31, 2025. Renewal by mutual
written agreement.

### E.2 Termination for Persistent Service Failure

Customer may terminate this Agreement without penalty upon thirty (30) days written notice where Provider
has failed to meet the availability commitment in Section B.1 in **three (3) or more consecutive calendar
months**.

> **Account management note — material.** Meridian has recorded availability below 99.95% in **six
> consecutive months** (October 2024 through March 2025). The condition in Section E.2 is satisfied and has
> been satisfied since December 2024.
>
> **Meridian currently holds an unexercised right to terminate this Agreement without penalty on thirty
> days notice.**
>
> This has not been raised by Meridian in any conversation to date, including the March 12 escalation call
> at which Patel set out four renewal conditions. It is not known whether Meridian's legal team has
> identified the provision. The four conditions Patel presented are consistent with a customer seeking
> remediation rather than exit, which suggests the right has not been actioned deliberately.
>
> The practical implication is that Meridian's negotiating position is considerably stronger than their
> stated position. Any renewal strategy should assume this may be identified before signature.

### E.3 Termination for Material Compliance Failure

Customer may terminate this Agreement immediately upon written notice where Provider has committed a
material breach of Schedule D (Data Residency) or of the Business Associate Agreement, and such breach is
not cured within fifteen (15) days of notice.

### E.4 Termination for Convenience

Neither party may terminate for convenience during the initial term.

---

## Schedule F — Compliance Obligations

### F.1 HIPAA

Provider acknowledges its status as a Business Associate under HIPAA and is bound by the separate Business
Associate Agreement (BAA-2023-0417-MHS).

### F.2 Audit Logging

Provider shall maintain access logs for all Customer Data recording principal identity, timestamp,
operation, and affected records. Logs shall be retained for a minimum of six (6) years and made available to
Customer within five (5) business days of request.

> **Account management note:** CASE-005 requests granular audit logging for PHI access at a level of detail
> beyond current platform capability. Section F.2 requires access logs but does not specify field-level or
> record-level granularity for PHI specifically. Meridian's requirement arises from a new internal
> compliance standard rather than from this Agreement — the request is therefore an enhancement, not a
> contractual remediation. Patel has nonetheless made it a renewal condition, which she is entitled to do
> at renewal even though it is not owed under the current term.

### F.3 Incident Notification

Provider shall notify Customer within **twenty-four (24) hours** of becoming aware of any unauthorised
access to, disclosure of, or loss of Customer Data.

### F.4 Right to Audit

Customer may audit Provider's controls relevant to Customer Data once per contract year, on thirty days
notice.

> **Account management note:** Meridian has not exercised the Section F.4 audit right. Nexus Financial
> Group's internal audit function has opened a file on platform controls under an equivalent provision in
> their agreement. If Meridian's compliance officer escalates the CASE-003 continuity concern formally, an
> audit request is a plausible next step.

---

## Schedule G — Fees and Adjustment

### G.1 Annual Adjustment

Fees increase by 3% on each anniversary of the Effective Date.

### G.2 Seat Reduction

Customer may not reduce licensed seat counts during the initial term. Seat reductions may be negotiated at
renewal.

> **Account management note:** Meridian's proposed reduction from $1,850,000 to $1,650,000 is a renewal
> negotiation under Section G.2 and is permitted. At 49% adoption (245 active of 500 licensed DataFlow
> seats as at March 2025), the reduction is well supported on utilisation grounds.

### G.3 Credit Application

Service credits are applied against the following month's invoice and are not payable in cash.

---

*Extract prepared for account management reference, March 2025. Full agreement held by Legal. Contract expires March 31, 2025 — renewal AT_RISK, see REN-001.*
