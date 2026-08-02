# Quarterly Business Review
## Meridian Healthcare Systems

**Document Type:** Quarterly Business Review
**Customer:** Meridian Healthcare Systems (CUST-001)
**Quarter:** Q1 2025 (January – March)
**Prepared By:** Sarah Chen, Customer Success Manager
**Date:** March 24, 2025
**Attendees (Customer):** Lisa Patel (Director of Data Platforms), Marcus Webb (VP Infrastructure)
**Attendees (Vendor):** Sarah Chen (CSM), Alex Rivera (Technical Account Manager)
**Executive Sponsor Status:** Dr. Robert Hayes — did not attend, third consecutive absence

---

## 1. Executive Summary

This quarter was materially difficult for the Meridian relationship. The customer experienced repeated
service disruptions that directly impacted clinical operations, including a four-hour complete platform
outage during patient records synchronization on January 8. Meridian has now recorded SLA breaches in
six consecutive months, and platform adoption has declined from 84% to 49% over the same period.

Lisa Patel opened the review by stating plainly that Meridian's clinical leadership has "lost confidence
in the reliability of the platform." She confirmed that Meridian's procurement team has scheduled a
competitive evaluation with an alternative vendor for the week of April 7. The executive sponsor,
Dr. Robert Hayes, has not attended a business review since Q2 2024 and did not respond to two direct
outreach attempts this quarter.

The renewal is due March 31, 2025 and is currently unsigned. Meridian has proposed reducing annual
commitment from $1.85M to $1.65M, contingent on a written reliability remediation plan.

**Overall assessment: the account is at critical risk of churn or significant downsell.**

---

## 2. Service Reliability Review

Reliability was the dominant topic of this review and consumed approximately 40 minutes of the
60-minute session.

### Incidents this quarter

- **January 8** — Complete DataFlow Platform outage, 4 hours 23 minutes. Patient records
  synchronization halted during morning admissions. Meridian's clinical staff reverted to manual
  paper-based intake across three facilities. Lisa Patel described this as "the single worst
  operational day we have had with any vendor."
- **January 22** — Data corruption in the InsightIQ analytics pipeline. Corrupted dashboard data was
  served to three clinical departments for approximately nineteen hours before detection. Root cause
  was identified as a race condition in the data ingestion layer. Meridian's quality team had to
  invalidate and re-run a month of departmental reporting.
- **February 15** — CloudSync multi-region replication lag exceeded six hours. This remains
  unresolved as of this review. Because Meridian operates under HIPAA data residency obligations,
  sustained replication lag creates a documented compliance exposure. Meridian's compliance officer
  has been formally notified internally.
- **February 28** — API rate limiting prevented full HL7 message throughput during peak admission
  hours, causing intake delays.

### SLA performance

Meridian's contracted uptime target is 99.95%. Actual uptime has fallen short every month for six
consecutive months, with January 2025 the worst at 99.65%. P1 response times have also exceeded the
15-minute contractual target in five of six months, reaching 35 minutes in January. Cumulative SLA
credits issued over the period total approximately $40,800.

Marcus Webb noted that SLA credits "do not compensate for cancelled surgeries and delayed admissions."
This point was repeated three times during the session and should be treated as the central theme of
Meridian's dissatisfaction.

---

## 3. Adoption and Usage

Adoption metrics have deteriorated in parallel with the reliability issues, and the two are almost
certainly linked.

Active users on the DataFlow Platform have fallen from 420 in October 2024 to 245 in March 2025,
against 500 licensed seats. This represents a decline in adoption from 84% to 49%. API call volume
has fallen from 2.8 million to 1.5 million monthly over the same window.

Lisa Patel explained the mechanism directly: after the January outage, two clinical departments
independently built manual workarounds and have not returned to the platform. She stated that
"teams stopped trusting the data, so they stopped using the data." Meridian is currently paying for
255 seats that are not being used.

This creates a compounding commercial problem. Low utilization gives Meridian's finance team a
straightforward argument for reducing license count at renewal, independent of the reliability
argument.

---

## 4. Open Items and Customer Requests

1. **HIPAA audit log enhancement** (open since March 10). Meridian requires granular audit logging
   for PHI access to satisfy a new internal compliance requirement. Lisa Patel indicated this is now
   a condition of renewal, not a nice-to-have.
2. **CloudSync replication lag** (open since February 15). Unresolved. Compliance exposure.
3. **Written reliability remediation plan.** Requested by Marcus Webb during this review. Meridian
   expects a named engineering owner, committed dates, and a rollback of the January root causes.
4. **Executive engagement.** Meridian has asked for our VP of Engineering to attend a dedicated
   reliability session before the renewal date.

---

## 5. Commercial Position

The current contract expires March 31, 2025. Three subscriptions are in PENDING_RENEWAL status
covering DataFlow Platform (500 seats), InsightIQ Analytics (300 seats), and CloudSync Enterprise
(200 seats), totalling $1.85M ARR.

Meridian's proposal is a reduction to $1.65M, achieved primarily by cutting DataFlow seats to reflect
actual usage. They have not committed to signing even at the reduced figure. Lisa Patel was explicit
that the competitive evaluation in April will proceed regardless of what we offer, and that the
outcome of that evaluation will determine whether Meridian renews for a full term or moves to a
short bridge extension while migrating.

The NPS score recorded for this account is -15, and the internal health score stands at 32.

---

## 6. Risks

- **Churn risk — critical.** Six months of SLA breaches, a documented clinical impact event, a
  disengaged executive sponsor, and an active competitive evaluation.
- **Downsell risk — high.** Even in a renewal scenario, 49% adoption makes a seat reduction very
  likely. Exposure is at least $200K and plausibly more.
- **Compliance escalation risk — medium to high.** The unresolved CloudSync replication lag touches
  HIPAA data residency. If Meridian's compliance officer escalates formally, this could trigger
  contractual remedies beyond standard SLA credits.
- **Reference risk.** Meridian was previously a named healthcare reference. That is no longer safe
  to assume, and the account should be removed from the reference list until further notice.

---

## 7. Recommended Actions

1. Escalate immediately to the VP of Customer Success and the VP of Engineering. This account requires
   executive sponsorship on our side to have any chance of recovery.
2. Deliver a written reliability remediation plan before March 31, with named owners and dates.
   Meridian has made this a renewal condition.
3. Resolve the CloudSync replication lag as the highest technical priority given the compliance
   dimension.
4. Schedule an executive-to-executive session between our VP of Engineering and Dr. Robert Hayes.
   Re-engaging the sponsor is essential.
5. Prepare a bridge extension option. Given the April competitive evaluation, a three-month extension
   may be more achievable than a full-term renewal and would preserve the relationship while we
   demonstrate reliability improvements.
6. Offer premium support at no additional cost for the next two quarters as a goodwill measure and a
   practical reliability improvement.
7. Do not lead the renewal conversation with pricing. Meridian's objection is reliability, and a
   discount without a credible remediation plan will be read as an admission that we cannot fix the
   platform.

---

*Next review scheduled: April 21, 2025 (or immediately following renewal resolution)*
