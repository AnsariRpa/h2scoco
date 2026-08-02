# Incident Report — INC-2025-0128
## GDPR Data Residency Violation — Nexus Financial Group

**Document Type:** Post-Incident Review
**Incident ID:** INC-2025-0128
**Related Support Case:** CASE-012
**Customer:** Nexus Financial Group (CUST-003)
**Severity:** P1 — Critical (Compliance)
**Status:** Resolved
**Incident Start:** January 28, 2025, 16:45 UTC (detected)
**Actual Exposure Start:** January 27, 2025, 22:50 UTC (determined retrospectively)
**Incident End:** January 29, 2025, 11:00 UTC
**Exposure Window:** Approximately 18 hours
**Incident Commander:** Priya Sharma, Compliance Solutions Architect
**Report Author:** Priya Sharma
**Report Date:** February 4, 2025
**Distribution:** Customer (David Kim, Victoria Ashworth), VP Engineering, CISO, Legal, DPO

---

## 1. Summary

CloudSync Enterprise replicated personally identifiable information belonging to EU-resident data
subjects into the US-East region, in violation of the data residency configuration in place for the
Nexus Financial Group tenant and in violation of GDPR Article 44 restrictions on third-country transfers.

The exposure window was approximately eighteen hours. Affected data comprised customer records for an
estimated 340,000 EU-resident data subjects, including names, addresses, account identifiers, and
transaction histories.

**The violation was identified by the customer's data governance team, not by our monitoring.** This is
the most significant finding of this review and has had consequences for the relationship extending well
beyond the technical fault.

Nexus Financial Group operates under Financial Conduct Authority supervision in the United Kingdom and
maintains GDPR obligations for EU-resident data. The firm has assessed the event as not requiring
supervisory authority notification, on the basis that data remained within our processing environment
under existing data processing agreements and was deleted within the exposure window. Nexus's Chief Risk
Officer characterised this assessment as marginal.

---

## 2. Customer Impact

**Systems affected:** CloudSync Enterprise, Nexus Financial Group tenant, EU-West primary region with
US-East failover target.

**Data affected:** Approximately 340,000 EU-resident data subject records. Categories included:

- Names and residential addresses
- Account identifiers and sort codes
- Transaction history (18-month rolling window)
- No special category data under GDPR Article 9 was involved. This was confirmed by field-level analysis
  and is the single most favourable fact in the incident.

**Business and regulatory impact as reported by the customer:**

- Nexus filed an internal data incident record and conducted an Article 33 assessment. Conclusion was
  that supervisory authority notification was not required, though Victoria Ashworth stated the
  assessment was "closer than I would ever want it to be."
- Nexus internal audit opened a file on platform controls. This file remains open as of the March 2025
  business review.
- Nexus legal commenced review of the contract's early termination provisions covering material
  compliance failures.
- Nexus paused all platform expansion discussions pending resolution of compliance items. Estimated
  opportunity cost is $300,000 to $400,000 in deferred ARR.
- Nexus's data governance team was required to produce evidence for their own auditors demonstrating
  that the transfer did not constitute an unlawful onward transfer.

**Data integrity:** No data was lost, corrupted, or accessed by unauthorised parties. Access logs for
the US-East replica were reviewed and showed no read access during the exposure window by any principal
other than the replication service itself.

---

## 3. Timeline

All times UTC.

| Time | Event |
|------|-------|
| Jan 27, 22:47 | Transient network partition affecting the EU-West region triggers CloudSync automated failover evaluation. |
| Jan 27, 22:50 | **Failover initiated to US-East.** Region pinning constraint is not evaluated in the failover code path. Replication of EU-resident PII to US-East begins. |
| Jan 27, 23:15 | EU-West region recovers. CloudSync remains in failover state pending manual failback per configuration. |
| Jan 28, 09:30 | Nexus data governance team runs a scheduled quarterly data residency attestation query against platform metadata APIs. |
| Jan 28, 14:20 | Nexus analyst identifies US-East replica containing EU-tagged records. Internal escalation begins at Nexus. |
| Jan 28, 16:45 | **David Kim contacts our support directly. Case CASE-012 opened at P1.** This is the first point at which we became aware of the violation. |
| Jan 28, 17:10 | Incident commander assigned. CISO and Data Protection Officer notified. |
| Jan 28, 18:00 | Violation confirmed. Region pinning bypass in failover path identified as cause. |
| Jan 28, 18:30 | Replication to US-East halted. Failback to EU-West initiated. |
| Jan 28, 20:15 | Failback complete. All Nexus traffic served from EU-West. |
| Jan 28, 21:00 | Secure deletion of US-East replica data initiated under DPO supervision. |
| Jan 29, 04:30 | Secure deletion complete. Deletion certificate generated. |
| Jan 29, 08:00 | Access log review complete. No unauthorised access identified during exposure window. |
| Jan 29, 11:00 | Incident closed. Preliminary findings shared with Nexus. |

---

## 4. Root Cause Analysis

**Immediate cause:** CloudSync's automated failover code path did not evaluate region pinning
constraints before selecting a failover target. The US-East region was selected on the basis of latency
and capacity availability alone.

**Underlying cause:** Region pinning was implemented as a constraint on the *primary placement* decision
and on manual region change operations. It was not implemented in the automated failover path. This was a
design gap present since the region pinning feature shipped, not a regression introduced by a recent
change.

The gap existed because failover was originally designed for availability optimisation, before data
residency became a product requirement. When region pinning was added, the failover path was not
identified as a placement decision requiring constraint evaluation.

**Why the exposure lasted eighteen hours:** CloudSync is configured for manual failback by default, to
avoid oscillation during unstable network conditions. EU-West recovered within 28 minutes, but the
service remained in failover state until manually returned. No alert exists for "operating in a
non-pinned region," because the system did not recognise the state as anomalous.

**Why we did not detect the violation:** There was no monitoring for data residency compliance state.
The platform could report which region served traffic, but nothing compared actual region against the
pinning constraint and alerted on divergence. Nexus's quarterly attestation query performed exactly this
comparison — which is why the customer found it and we did not.

---

## 5. Resolution

Replication to US-East was halted and traffic failed back to EU-West. All EU-resident data written to
the US-East replica was securely deleted under Data Protection Officer supervision, with a deletion
certificate provided to Nexus on January 30.

Access logs covering the full exposure window were reviewed. No principal other than the replication
service itself accessed the replicated data. This finding was material to Nexus's Article 33 assessment.

Immediate hardening applied January 29:

- Region pinning constraints enforced in the automated failover path.
- Failover target selection now rejects any target violating a pinning constraint, and fails the
  failover rather than proceeding, escalating to on-call instead.
- Alerting added for any tenant operating outside its pinned region.

---

## 6. Corrective Actions

| ID | Action | Owner | Due | Status |
|----|--------|-------|-----|--------|
| CA-1 | Enforce region pinning constraints in automated failover target selection | Platform Engineering | Jan 29, 2025 | Complete |
| CA-2 | Alert on any tenant operating outside its configured pinned region | Platform Engineering | Jan 29, 2025 | Complete |
| CA-3 | Continuous data residency compliance monitoring with automated attestation reporting | Platform Engineering | Feb 28, 2025 | Complete |
| CA-4 | Audit all placement and movement code paths for pinning constraint evaluation | Platform Engineering | Feb 21, 2025 | Complete — 1 additional gap found in backup restore path, corrected |
| CA-5 | Automatic failback when the pinned region recovers, for residency-constrained tenants | Platform Engineering | Mar 31, 2025 | Complete |
| CA-6 | Customer-facing residency attestation API so customers can verify continuously | Product | Apr 30, 2025 | In progress |
| CA-7 | Regulator-grade written root cause analysis delivered to Nexus | Priya Sharma | Feb 4, 2025 | Complete |
| CA-8 | Secure deletion certificate delivered to Nexus | DPO | Jan 30, 2025 | Complete |

---

## 7. SLA and Contractual Consequence

Nexus's contracted uptime target is 99.99%. January 2025 uptime was 99.92%, a breach, though this
incident did not itself cause unavailability — service remained available throughout, in the wrong
region. SLA credits of $12,000 were issued for January 2025 relating to availability breaches.

As with the TerraForge data loss event, the SLA framework measures availability and therefore provides no
meaningful remedy for a compliance violation. Nexus did not request credits and Victoria Ashworth
explicitly declined a commercial discussion, stating that "credits do not resolve a control finding."

The contract's early termination clause covering material compliance failures is under review by Nexus
legal. No determination had been communicated as of the March 2025 business review. Contract value at
risk is $2.1M ARR.

---

## 8. Observations for Account Management

Three observations bear directly on how this account should be handled.

**Customer-side detection is the core problem.** Nexus found a compliance violation in our product before
we did, using a query against our own metadata APIs. Every subsequent conversation has been shaped by
this fact. It is very difficult to argue that platform controls are adequate for regulated workloads when
the customer's quarterly attestation is the detection mechanism. CA-3 and CA-6 exist specifically to
change this, and completing CA-6 should be treated as commercially urgent rather than a product nicety.

**This is one of two silent-failure incidents on this account.** The February 20 encryption key rotation
failure (CASE-013) also failed without alerting. Victoria Ashworth has connected these two events
explicitly, and her stated position is that Nexus's control framework assumes automated controls either
succeed or alert. Two independent silent failures within a month is the evidence base for her assertion
that the framework is invalidated. Any third silent failure on this account should be assumed to trigger
the termination clause determination.

**The commercial risk is regulatory, not competitive.** Nexus has no migration project, adoption is
strong at 800 seats across two products, and operational users are satisfied — NPS is 5, materially
better than other at-risk accounts. This account will not leave because it is dissatisfied. It may be
required to leave by its own risk function. That distinction should govern the response: the correct
interventions are engineering attestations and control evidence, not commercial concessions or
relationship management.

---

*Report distributed February 4, 2025. Customer acknowledgement received from David Kim February 5, 2025. Referred to Legal and DPO January 28, 2025. Nexus internal audit file remains open.*
