# Incident Report — INC-2025-0108
## Complete DataFlow Platform Outage — Meridian Healthcare Systems

**Document Type:** Post-Incident Review
**Incident ID:** INC-2025-0108
**Related Support Case:** CASE-001
**Customer:** Meridian Healthcare Systems (CUST-001)
**Severity:** P1 — Critical
**Status:** Resolved
**Incident Start:** January 8, 2025, 03:22 UTC
**Incident End:** January 8, 2025, 07:45 UTC
**Total Duration:** 4 hours 23 minutes
**Incident Commander:** Alex Rivera, Technical Account Manager
**Report Author:** Alex Rivera
**Report Date:** January 15, 2025
**Distribution:** Customer (Lisa Patel, Marcus Webb), VP Engineering, VP Customer Success

---

## 1. Summary

The DataFlow Platform experienced a complete service outage for Meridian Healthcare Systems lasting
4 hours 23 minutes. The outage began at 03:22 UTC and coincided with Meridian's scheduled overnight
patient records synchronisation window, which feeds morning admissions processing across three
hospital facilities.

All data ingestion and pipeline execution halted. No data was lost, but no data was processed during
the window. Meridian's clinical intake systems consequently had no updated patient records available
at the start of the 06:00 local admissions period, and Meridian reverted to manual paper-based intake
procedures at three facilities.

This incident is the most operationally severe event recorded on this account and was cited by the
customer as the primary reason for a subsequent loss of confidence in the platform.

---

## 2. Customer Impact

**Systems affected:** DataFlow Platform, all pipelines for the Meridian tenant.

**Business impact as reported by the customer:**

- Patient records synchronisation did not complete. Approximately 4,200 patient record updates were
  queued and unprocessed at the start of the admissions window.
- Three hospital facilities activated manual paper-based intake contingency procedures for
  approximately five hours.
- Meridian reported delays to morning admissions and two elective procedures rescheduled. Meridian's
  clinical operations lead documented the event in their internal incident management system as a
  Category 2 clinical operations disruption.
- Meridian's data platform team allocated six staff to contingency response during the outage.

Lisa Patel, Meridian's Director of Data Platforms, characterised the day as "the single worst
operational day we have had with any vendor." This statement was made during the January 9 follow-up
call and repeated at the Q1 business review.

**Data integrity:** No data loss occurred. All queued records were processed successfully following
service restoration, with the backlog cleared by 09:15 UTC.

---

## 3. Timeline

All times UTC.

| Time | Event |
|------|-------|
| 03:22 | Automated monitoring detects pipeline execution failures in the Meridian tenant. Alert raised to on-call engineering. |
| 03:26 | On-call engineer acknowledges alert. Initial assessment identifies pipeline orchestration service unresponsive. |
| 03:41 | Attempted service restart. Restart fails; orchestration service returns to unresponsive state within 90 seconds. |
| 03:55 | Incident escalated to P1. Incident commander assigned. |
| 04:10 | Root cause investigation identifies connection pool exhaustion against the metadata store. |
| 04:30 | Customer notified via automated status update and direct email to Lisa Patel. **Note: this is 68 minutes after detection and represents a notification SLA breach.** |
| 04:52 | Attempted mitigation by increasing connection pool limits. Partial improvement; service accepts connections but pipelines continue to fail. |
| 05:20 | Secondary cause identified: orphaned connections from a failed deployment on January 7 were not released, and the connection reaper had itself deadlocked. |
| 05:45 | Meridian confirms activation of manual intake contingency at three facilities. |
| 06:15 | Decision taken to restart the metadata store connection reaper and force-release orphaned connections. |
| 06:48 | Connection reaper restarted. Orphaned connections released. Orchestration service returns to healthy state. |
| 07:10 | Pipeline execution resumes. Backlog processing begins. |
| 07:45 | All pipelines confirmed healthy. Incident declared resolved. |
| 09:15 | Backlog fully cleared. All 4,200 queued patient record updates processed. |

---

## 4. Root Cause Analysis

**Immediate cause:** Connection pool exhaustion against the metadata store, preventing the pipeline
orchestration service from acquiring the connections required to schedule and execute pipeline runs.

**Underlying cause:** A routine deployment to the orchestration service on January 7 at 22:00 UTC
terminated abnormally. The deployment rollback completed successfully from an application standpoint,
but did not release database connections held by the terminated process instances. These orphaned
connections accumulated over approximately five hours.

**Contributing cause — the significant one:** The connection reaper process, which exists specifically
to detect and release orphaned connections, had itself entered a deadlocked state. The reaper's own
health check reported healthy because the check verified process liveness rather than functional
progress. As a result, the safety mechanism designed to prevent exactly this failure mode was
non-functional and reported no fault.

**Why detection was delayed:** Monitoring was configured to alert on pipeline execution failures rather
than on connection pool utilisation. Connection pool saturation was therefore only visible after it had
already caused customer-facing failures. Utilisation had been climbing from 22:00 UTC onward and would
have been detectable more than four hours before impact.

**Why the customer notification was late:** The 68-minute gap between detection and customer
notification occurred because the notification workflow requires incident commander assignment, which
did not happen until 03:55 — 33 minutes after detection. For a P1 affecting a healthcare customer this
is not defensible and is addressed in the actions below.

---

## 5. Resolution

Service was restored by manually restarting the deadlocked connection reaper and force-releasing
orphaned connections held by the terminated January 7 deployment processes. The orchestration service
recovered without requiring a restart once connections were available.

Immediate hardening applied on January 8 following restoration:

- Connection pool utilisation alerting enabled at 70% and 85% thresholds for all tenants.
- Connection reaper health check replaced with a functional progress check rather than a liveness check.
- Deployment rollback procedure amended to include explicit connection cleanup verification.

---

## 6. Corrective Actions

| ID | Action | Owner | Due | Status |
|----|--------|-------|-----|--------|
| CA-1 | Connection pool utilisation alerting at 70%/85% for all tenants | Platform Engineering | Jan 8, 2025 | Complete |
| CA-2 | Replace connection reaper liveness check with functional progress check | Platform Engineering | Jan 8, 2025 | Complete |
| CA-3 | Amend deployment rollback runbook to verify connection release | Release Engineering | Jan 17, 2025 | Complete |
| CA-4 | Reduce P1 customer notification target to 15 minutes from detection, decoupled from incident commander assignment | Support Operations | Jan 31, 2025 | Complete |
| CA-5 | Audit all safety and reaper processes for liveness-versus-progress health check patterns | Platform Engineering | Feb 28, 2025 | Complete — 4 additional instances identified and corrected |
| CA-6 | Implement automated orphaned connection detection independent of the reaper process | Platform Engineering | Mar 31, 2025 | Complete |
| CA-7 | Deliver written root cause analysis to Meridian | Alex Rivera | Jan 15, 2025 | Complete |

---

## 7. SLA Consequence

Meridian's contracted uptime target is 99.95%, permitting approximately 21.9 minutes of downtime per
month. This single incident consumed 263 minutes.

January 2025 uptime for the Meridian tenant was 99.65%. SLA credits of $15,000 were issued for the
month, the largest single-month credit issued to this account.

This incident contributed to a six-consecutive-month SLA breach pattern on the account.

---

## 8. Observations for Account Management

Three points are relevant to the commercial relationship and are recorded here deliberately.

First, the failure of the connection reaper is materially more damaging to customer confidence than the
outage itself. Meridian's technical staff understand that outages occur. What Marcus Webb raised
repeatedly in the follow-up call was that our safety mechanism failed silently and reported healthy.
This is the same class of concern raised independently by Nexus Financial Group regarding silent key
rotation failure, and the pattern is likely to be noticed if both customers ever compare notes.

Second, the 68-minute notification delay compounded the operational impact. Meridian activated manual
contingency at 05:45, more than two hours into the outage. Had they been notified at 03:30 rather than
04:30, contingency activation would have been earlier and the admissions disruption reduced.

Third, this incident has had a durable effect on adoption. Two clinical departments built manual
workarounds during the outage and had not returned to the platform as of the March business review.
Adoption on the account declined from 71% in December to 49% in March. The revenue consequence of this
single incident therefore extends well beyond the $15,000 credit issued.

---

*Report distributed January 15, 2025. Customer acknowledgement received from Lisa Patel January 16, 2025.*
