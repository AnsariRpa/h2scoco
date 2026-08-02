# Incident Report — INC-2024-1203
## Permanent Telemetry Data Loss — TerraForge Manufacturing

**Document Type:** Post-Incident Review
**Incident ID:** INC-2024-1203
**Related Support Case:** CASE-007
**Customer:** TerraForge Manufacturing (CUST-002)
**Severity:** P1 — Critical
**Status:** Resolved (data unrecoverable)
**Incident Start:** December 3, 2024, 22:00 UTC
**Incident End:** December 4, 2024, 14:30 UTC
**Total Duration:** 16 hours 30 minutes
**Data Loss Window:** Approximately 2 hours (22:00 – 00:05 UTC)
**Incident Commander:** Carlos Mendez, Support Engineer
**Report Author:** Carlos Mendez
**Report Date:** December 11, 2024
**Distribution:** Customer (James Wright, Hans Mueller), VP Engineering, VP Customer Success, Legal

---

## 1. Summary

During a scheduled maintenance window, approximately two hours of IoT sensor telemetry data from
TerraForge Manufacturing was permanently lost. The data was not written to durable storage and no
recoverable copy exists in either our systems or the customer's edge collectors.

This is a permanent data loss event, not a service availability event. The distinction is important:
service was restored, but the lost data cannot be reconstructed. TerraForge has stated that this
creates an unrecoverable gap in their ISO 9001 quality records for the affected production lines.

This incident is the most consequential event in the TerraForge relationship and is cited by the
customer in every subsequent commercial discussion, including their March 2025 request to reduce
contract scope.

---

## 2. Customer Impact

**Systems affected:** DataFlow Platform ingestion pipeline for TerraForge IoT sensor telemetry.

**Data lost:** Approximately two hours of sensor telemetry from four production lines. Estimated volume
is 1.4 million individual sensor readings covering temperature, pressure, vibration, and dimensional
tolerance measurements.

**Business impact as reported by the customer:**

- TerraForge maintains ISO 9001 certification requiring continuous quality measurement records for
  manufactured components. The two-hour gap covers approximately 1,850 manufactured units for which no
  automated quality telemetry exists.
- TerraForge's quality engineering team was required to perform manual physical inspection sampling on
  the affected production batch, at a reported internal cost of approximately 40 staff hours.
- TerraForge disclosed the gap to two automotive customers under their quality agreement obligations.
  James Wright confirmed that neither customer rejected the batch, but both required written
  explanation.
- TerraForge's quality engineering group subsequently reverted compliance-critical record keeping to a
  legacy on-premises system and had not migrated back as of March 2025.

**Data integrity:** The lost data is unrecoverable. This was confirmed on December 4 after
investigation of write-ahead logs, replica state, and customer-side edge collector buffers.

---

## 3. Timeline

All times UTC.

| Time | Event |
|------|-------|
| Dec 3, 21:45 | Scheduled maintenance window opens. Customer notified 48 hours in advance per standard procedure. |
| Dec 3, 22:00 | Ingestion service placed into maintenance mode. Expected behaviour is that incoming telemetry buffers to a durable spool for replay after maintenance. |
| Dec 3, 22:00 | **Spool writer fails to initialise.** No alert raised. Incoming telemetry is acknowledged to the customer's edge collectors but discarded. |
| Dec 3, 22:04 | Customer edge collectors receive successful acknowledgements and clear their local buffers. This is the point at which the data becomes unrecoverable. |
| Dec 4, 00:05 | Maintenance completes. Ingestion service resumes normal operation. Live telemetry flows correctly from this point. |
| Dec 4, 06:30 | TerraForge quality analyst notices a gap in overnight dashboard data and contacts support. |
| Dec 4, 07:15 | Support confirms the gap and escalates to P1. |
| Dec 4, 09:00 | Investigation identifies spool writer initialisation failure. Replay attempt initiated. |
| Dec 4, 10:30 | Replay attempt fails — no spooled data exists to replay. |
| Dec 4, 11:45 | Customer edge collector buffers checked. Buffers were cleared following successful acknowledgement. No source copy available. |
| Dec 4, 13:00 | Data confirmed unrecoverable. Customer notified by phone (Carlos Mendez to James Wright). |
| Dec 4, 14:30 | Incident closed as resolved with permanent data loss. |

---

## 4. Root Cause Analysis

**Immediate cause:** The durable spool writer failed to initialise when the ingestion service entered
maintenance mode. Incoming telemetry was therefore acknowledged but never persisted.

**Underlying cause:** A configuration change deployed on November 28 altered the spool storage path.
The new path did not exist and had not been created by the deployment. The spool writer's initialisation
failed on the missing path.

**Contributing cause — the critical design flaw:** The ingestion service was designed to acknowledge
receipt to edge collectors *before* confirming durable persistence. Under normal operation this is
acceptable because persistence follows within milliseconds. During this incident it meant the service
sent success acknowledgements for data it had discarded. The customer's edge collectors, behaving
correctly, cleared their local buffers on receipt of those acknowledgements. **Our incorrect
acknowledgement is what destroyed the only recoverable copy of the data.**

This is the central finding of this review. Had the service returned failures, the edge collectors would
have retained and retried the data, and no loss would have occurred. The outage would have been visible
and inconvenient rather than destructive.

**Why the failure was silent:** Spool writer initialisation failure was logged at WARN level and did not
raise an alert. There was no monitoring on spool write throughput, so a spool receiving zero writes
during a maintenance window was indistinguishable from a spool operating normally.

**Why detection took eight hours:** Detection came from the customer, not from our monitoring. No
internal alert fired at any point during the incident.

---

## 5. Resolution

Service resumed normal operation automatically when maintenance mode ended at 00:05 UTC, as the spool
writer is only used during maintenance windows. No remediation was required to restore service.

The lost data could not be recovered. Recovery options investigated and eliminated:

- **Spool replay** — no data spooled.
- **Write-ahead log recovery** — WAL is written after acknowledgement, not before. No entries exist.
- **Replica state** — replicas receive data post-persistence. No entries exist.
- **Customer edge collector buffers** — cleared following our acknowledgements.
- **Customer-side raw sensor archives** — TerraForge does not retain a separate raw archive, having
  relied on the platform as the system of record.

---

## 6. Corrective Actions

| ID | Action | Owner | Due | Status |
|----|--------|-------|-----|--------|
| CA-1 | Change acknowledgement semantics to acknowledge only after durable persistence confirmed | Platform Engineering | Jan 10, 2025 | Complete |
| CA-2 | Spool writer initialisation failure escalated from WARN to CRITICAL with paging alert | Platform Engineering | Dec 5, 2024 | Complete |
| CA-3 | Add spool write throughput monitoring with zero-write alerting during maintenance windows | Platform Engineering | Dec 12, 2024 | Complete |
| CA-4 | Deployment validation to verify all configured storage paths exist before completion | Release Engineering | Dec 20, 2024 | Complete |
| CA-5 | Audit all acknowledge-before-persist patterns across ingestion services | Platform Engineering | Jan 31, 2025 | Complete — 2 additional services identified and corrected |
| CA-6 | Pre-maintenance checklist to include spool writer health verification | Support Operations | Dec 12, 2024 | Complete |
| CA-7 | Customer guidance published recommending independent raw archive retention | Product | Feb 14, 2025 | Complete |
| CA-8 | Written root cause analysis delivered to TerraForge | Carlos Mendez | Dec 11, 2024 | Complete |

---

## 7. SLA and Commercial Consequence

TerraForge's contracted uptime target is 99.90%. This incident occurred during an approved maintenance
window and therefore did not count against the availability calculation. December 2024 uptime was
recorded as 99.75%, breaching the target due to unrelated incidents.

SLA credits of $7,200 were issued for December 2024. **The contract contains no provision for data loss
compensation**, a point raised by TerraForge's legal team in January 2025. Hans Mueller subsequently
described the credit as "compensation calculated against the wrong measure."

This is a legitimate criticism. The SLA measures availability, and this incident did not primarily
affect availability. A customer can experience permanent, unrecoverable data loss under our current
contract and receive no contractual remedy at all. This gap has been referred to Legal and Product for
review.

---

## 8. Observations for Account Management

This incident should be understood as structurally different from an outage, and the account strategy
should reflect that.

An outage is remediable in the customer's perception: service is restored, and confidence can be rebuilt
through a period of stability. Permanent data loss is not remediable. The ISO 9001 record gap at
TerraForge is a permanent artifact that will exist in their quality documentation indefinitely, and it
will resurface at every audit.

Consequently, reliability improvements alone will not restore this relationship to its prior state. The
December event is cited in TerraForge's March 2025 request to drop SecureVault Pro and halve DataFlow
licences, and it appears in the internal build-versus-buy proposal their data engineering team has put to
the board.

Two further points:

The acknowledge-before-persist design flaw is the element most damaging to technical credibility. James
Wright understood the implication immediately during the December 4 call: our system told his system the
data was safe when it was not, and that assurance is what caused the loss. This is a correctness failure,
not a reliability failure, and technical buyers weigh the two very differently.

The absence of any data loss remedy in the contract has become a commercial liability. TerraForge
received $7,200 for an event that cost them 40 staff hours, two customer disclosures, and a permanent
compliance gap. Whatever the contract says, that ratio is not defensible in a renewal conversation.

---

*Report distributed December 11, 2024. Customer acknowledgement received from James Wright December 12, 2024. Escalated to Legal January 8, 2025 following TerraForge legal enquiry regarding data loss remedies.*
